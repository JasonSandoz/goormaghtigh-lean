#!/usr/bin/env python3
"""t12 P2 dispatch wrapper (swarm125): E1 backstop + E2 peak verifier hook.

Closes swarm123_t12_fold_audit B3 (no E1 wrapper) as code; dispatch
itself stays gated on main sign-off + fold_ok=1 (B1/B2/B7 untouched
here). Spec: swarm117_t12_f5_fixed.md R9/R10, sign-off package
E1/E2/H1/H2/nits-D, swarm122_t12_p2.md dispatch core. H2 OPEN,
span 5/7 gap 2, GRH=1, delta_paid=0, closes=0, caps frozen.

Producer (R9/E1): spawns drafts/t12_p2_pilot.py --run in its own
session/process group (start_new_session), streams every line
verbatim (stdout + optional --log, flush per line). Backstop kill
at 450s from wrapper spawn epoch (monotonic; spawn precedes pilot
process start, so kill is never later than pilot-epoch+450s):
SIGTERM to the whole process group (incl. any PARI child), 5s
grace, then SIGKILL to the group. Occupancy only, zero extra
counted work; in-flight unit counts 0 unless already flushed to
PROGRESS (R6 merge derives the counted prefix from the log).
A backstop-killed slot emits no RESULT; the wrapper writes exactly

  record=wrapper_kill lane=P2 segment_start_index=<start> lane_base=0
  stop=backstop_kill elapsed_s=<ceil> overrun_s=<max(0,elapsed_s-300)>
  GRH=1 delta_paid=0 closes=0

(one line; field set/order as listed, lane pinned per nits-D; no
counters, no log_asserts_ok). elapsed_s is ceiling monotonic
seconds from spawn epoch to record emission after reap (true
occupancy, grace included) -- judgement pin, spec does not fix
the emission-vs-kill-instant choice. Wrapper exit 124 on backstop.

Verifier hook (R10/E2, peak-10): each HIT line spawns an
independent verifier as an extra slot immediately, producer never
paused. Dedup by exact u before spawn (later duplicates spawn
nothing; also_refs passed as pass-through env metadata if known at
spawn, else alias inheritance at merge from the HIT lines).
Verifiers run one at a time; a queued second-distinct-e_type
candidate goes first (e_type used for queue order only, never
forwarded). No spawn once two distinct e_types are verifier-
confirmed. Hard 300s kill of the verifier process group, no 450s
extension, no auto-retry; overrun_s=max(0,elapsed_s-300), normally
0 (nits-D). Verifier inputs are u, v, candidate_ref, sha256 only
(H2): substituted as {u} {v} {candidate_ref} {sha256} in
--verifier-cmd (shlex-quoted) and exported as T12_U/T12_V/
T12_CANDIDATE_REF/T12_SHA256 (+ T12_ALSO_REFS metadata). Producer
coords are passed ONLY as comparison-target metadata (swarm127,
closing the swarm126 gap so coords_mismatch can fire through the
hook): exported as T12_PRODUCER_COORDS (explicitly set from the
HIT line, '' if absent, so no inherited stale value leaks) and
substitutable as {producer_coords}; the verifier consults them
only after recomputing coords itself (H2-legal). Producer e_type
is never passed. Verifier stdout passes through
verbatim (its RESULT is its own, R10 field set). Timeout/crash
with no verifier RESULT emitted => wrapper authors exactly

  record=wrapper_unverified lane=verifier candidate_ref=<ref> u=<u>
  verdict=unverified_timeout|unverified_crash elapsed_s=<ceil>
  overrun_s=<max(0,elapsed_s-300)> GRH=1 delta_paid=0 closes=0

(no log_asserts_ok/coords/e_type, nothing invented; unverified is
never rejected, dispatch state frozen until main's explicit act).
After the producer ends the wrapper drains the verifier queue
(verifier occupancy is the separate E2 slot, own 300s cap).

--run requires an explicit verifier choice: --verifier-cmd '...'
or --verifier-manual (main spawns R10 verifier itself off the HIT
lines; wrapper emits no extra record). Caps are frozen: there is
no CLI override for 450s/300s (small values exist only as internal
parameters exercised by --self-test). Exit codes (judgement pin):
0 clean; producer exit propagated if nonzero; 124 backstop kill;
3 producer clean but >=1 wrapper_unverified; 2 usage/refusal
(incl. --log path already exists: never mix segments in one log).
SIGTERM/SIGINT to the wrapper kills both process groups, exit
128+signum, no record invented.

Default mode is --self-test only: fake producers/verifiers plus
the pilot's own --self-test through the wrapper. No full run.
"""
import argparse
import math
import os
import queue
import re
import shlex
import signal
import subprocess
import sys
import threading
import time

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PILOT = os.path.join(REPO, 'drafts', 't12_p2_pilot.py')
LANE, LANE_BASE = 'P2', 0
CAP_S, BACKSTOP_S, VERIFIER_CAP_S, GRACE_S = 300, 450, 300, 5

HIT_RE = re.compile(
    r'^HIT .*candidate_ref=(?P<ref>\S+) u=(?P<u>\[[^\]]*\]) '
    r'v=(?P<v>\[[^\]]*\])(?: coords=(?P<coords>\[[^\]]*\]))? '
    r'.*e_type=\((?P<ea>\d+),\s*(?P<eb>\d+)\)'
    r'.* sha256=(?P<sha>\S+)')


def parse_hit(line):
    m = HIT_RE.match(line)
    if not m:
        return None
    d = m.groupdict()
    d['e_type'] = (int(d.pop('ea')), int(d.pop('eb')))
    d['u_key'] = re.sub(r'\s+', '', d['u'])  # exact-u dedup key
    # producer coords: comparison target only (T12_PRODUCER_COORDS);
    # '' when the HIT line carries none (never invented)
    d['coords'] = re.sub(r'\s+', '', d['coords'] or '')
    return d


def wrapper_kill_record(segment_start_index, elapsed_s):
    return (f'record=wrapper_kill lane={LANE} '
            f'segment_start_index={segment_start_index} '
            f'lane_base={LANE_BASE} stop=backstop_kill '
            f'elapsed_s={elapsed_s} '
            f'overrun_s={max(0, elapsed_s - CAP_S)} '
            f'GRH=1 delta_paid=0 closes=0')


def wrapper_unverified_record(ref, u, verdict, elapsed_s):
    return (f'record=wrapper_unverified lane=verifier '
            f'candidate_ref={ref} u={u} verdict={verdict} '
            f'elapsed_s={elapsed_s} '
            f'overrun_s={max(0, elapsed_s - CAP_S)} '
            f'GRH=1 delta_paid=0 closes=0')


def kill_pgroup(proc, grace_s):
    """SIGTERM whole group, grace, SIGKILL group; reap leader."""
    try:
        pgid = os.getpgid(proc.pid)
    except (ProcessLookupError, PermissionError):
        pgid = None
    if pgid is not None:
        for sig, wait in ((signal.SIGTERM, grace_s), (signal.SIGKILL, None)):
            try:
                os.killpg(pgid, sig)
            except (ProcessLookupError, PermissionError):
                break
            if wait is None:
                break
            try:
                proc.wait(timeout=wait)
                # leader dead; sweep any group survivors (PARI child
                # that ignored TERM while leader exited)
                try:
                    os.killpg(pgid, signal.SIGKILL)
                except (ProcessLookupError, PermissionError):
                    pass
                break
            except subprocess.TimeoutExpired:
                continue
    try:
        proc.wait(timeout=10)
    except subprocess.TimeoutExpired:
        proc.kill()
        proc.wait()


class Emitter:
    def __init__(self, log_path=None, sink=None):
        self.lock = threading.Lock()
        self.sink = sink  # list, for self-test capture
        self.log = open(log_path, 'x') if log_path else None

    def emit(self, line):
        with self.lock:
            if self.sink is not None:
                self.sink.append(line)
            else:
                print(line, flush=True)
            if self.log:
                self.log.write(line + '\n')
                self.log.flush()

    def close(self):
        if self.log:
            self.log.close()


class VerifierHook:
    """R10/E2: one verifier at a time, dedup by exact u, hard cap."""

    def __init__(self, cmd_template, cap_s, grace_s, emitter):
        self.cmd_template = cmd_template  # None => manual (main spawns)
        self.cap_s, self.grace_s = cap_s, grace_s
        self.emitter = emitter
        self.seen_u = {}        # u_key -> first candidate_ref
        self.also_refs = {}     # u_key -> [duplicate refs]
        self.confirmed_e = set()
        self.unverified = 0
        self.spawned = []       # candidate_refs, spawn order
        self._pending = []      # queued hit dicts
        self._cond = threading.Condition()
        self._done = False
        self._current = None    # running verifier Popen
        self.thread = None
        if cmd_template is not None:
            self.thread = threading.Thread(target=self._loop, daemon=True)
            self.thread.start()

    def on_hit(self, hit):
        with self._cond:
            if hit['u_key'] in self.seen_u:
                self.also_refs.setdefault(hit['u_key'], []).append(hit['ref'])
                return
            self.seen_u[hit['u_key']] = hit['ref']
            if self.cmd_template is not None:
                self._pending.append(hit)
                self._cond.notify()

    def _pick(self):
        """Second-distinct-e_type candidate first, else HIT order."""
        for i, h in enumerate(self._pending):
            if self.confirmed_e and h['e_type'] not in self.confirmed_e:
                return self._pending.pop(i)
        return self._pending.pop(0)

    def _loop(self):
        while True:
            with self._cond:
                while not self._pending and not self._done:
                    self._cond.wait()
                if not self._pending:
                    return
                hit = self._pick()
                if len(self.confirmed_e) >= 2:
                    continue  # two-verified-types stop: no spawn
            self._run_one(hit)

    def _run_one(self, hit):
        cmd = self.cmd_template
        for k in ('u', 'v', 'ref', 'sha', 'coords'):
            placeholder = {'ref': '{candidate_ref}', 'sha': '{sha256}',
                           'coords': '{producer_coords}'}.get(
                k, '{%s}' % k)
            cmd = cmd.replace(placeholder,
                              shlex.quote(hit.get(k, '')))
        # T12_PRODUCER_COORDS set explicitly ('' if HIT had none):
        # overrides any inherited stale value; comparison target only
        env = dict(os.environ, T12_U=hit['u'], T12_V=hit['v'],
                   T12_CANDIDATE_REF=hit['ref'], T12_SHA256=hit['sha'],
                   T12_PRODUCER_COORDS=hit.get('coords', ''),
                   T12_ALSO_REFS=','.join(
                       self.also_refs.get(hit['u_key'], [])))
        t0 = time.monotonic()
        self.spawned.append(hit['ref'])
        proc = subprocess.Popen(cmd, shell=True, cwd=REPO, env=env,
                                stdout=subprocess.PIPE,
                                stderr=subprocess.STDOUT, text=True,
                                start_new_session=True)
        self._current = proc
        lines = []

        def drain():
            for line in proc.stdout:
                line = line.rstrip('\n')
                lines.append(line)
                self.emitter.emit(line)
        dt = threading.Thread(target=drain, daemon=True)
        dt.start()
        timed_out = False
        try:
            proc.wait(timeout=self.cap_s)
        except subprocess.TimeoutExpired:
            timed_out = True
            kill_pgroup(proc, self.grace_s)
        dt.join(timeout=5)
        self._current = None
        elapsed = math.ceil(time.monotonic() - t0)
        result = [l for l in lines if l.startswith('RESULT')]
        if result:
            m = re.search(r'verdict=confirmed.*e_type=\((\d+),\s*(\d+)\)|'
                          r'e_type=\((\d+),\s*(\d+)\).*verdict=confirmed',
                          result[-1])
            if m:
                g = [x for x in m.groups() if x is not None]
                with self._cond:
                    self.confirmed_e.add((int(g[0]), int(g[1])))
            return
        verdict = 'unverified_timeout' if timed_out else 'unverified_crash'
        self.unverified += 1
        self.emitter.emit(wrapper_unverified_record(
            hit['ref'], hit['u'], verdict, elapsed))

    def finish(self):
        with self._cond:
            self._done = True
            self._cond.notify()
        if self.thread:
            self.thread.join()

    def abort(self):
        if self._current is not None:
            kill_pgroup(self._current, self.grace_s)


def run_wrapped(cmd, *, segment_start_index=0, backstop_s=BACKSTOP_S,
                verifier_cmd=None, verifier_cap_s=VERIFIER_CAP_S,
                grace_s=GRACE_S, emitter=None):
    """Spawn cmd in own pgroup; stream; HIT->verifier; backstop kill.

    Returns (exit_code, hook). Internal caps are parameters only so
    --self-test can use seconds-scale values; CLI pins 450/300.
    """
    emitter = emitter or Emitter()
    hook = VerifierHook(verifier_cmd, verifier_cap_s, grace_s, emitter)
    t0 = time.monotonic()
    proc = subprocess.Popen(cmd, cwd=REPO, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, text=True,
                            start_new_session=True)
    q = queue.Queue()

    def drain():
        for line in proc.stdout:
            q.put(line.rstrip('\n'))
        q.put(None)
    threading.Thread(target=drain, daemon=True).start()

    state = {'sig': None}

    def on_signal(signum, _frame):
        state['sig'] = signum
    old = {s: signal.signal(s, on_signal)
           for s in (signal.SIGTERM, signal.SIGINT)}
    backstop_hit = False
    try:
        while True:
            if state['sig'] is not None:
                kill_pgroup(proc, grace_s)
                hook.abort()
                return 128 + state['sig'], hook
            if time.monotonic() - t0 >= backstop_s and proc.poll() is None:
                backstop_hit = True
                kill_pgroup(proc, grace_s)
                break
            try:
                line = q.get(timeout=0.05)
            except queue.Empty:
                if proc.poll() is not None and q.empty():
                    break
                continue
            if line is None:
                break
            emitter.emit(line)
            hit = parse_hit(line)
            if hit:
                hook.on_hit(hit)
        # flush any lines already queued before a backstop kill
        while True:
            try:
                line = q.get_nowait()
            except queue.Empty:
                break
            if line is None:
                break
            emitter.emit(line)
            hit = parse_hit(line)
            if hit and not backstop_hit:
                hook.on_hit(hit)
        proc.wait()
        if backstop_hit:
            elapsed = math.ceil(time.monotonic() - t0)
            emitter.emit(wrapper_kill_record(segment_start_index, elapsed))
        hook.finish()  # drain E2 slot (own cap) even after backstop
        if backstop_hit:
            return 124, hook
        if proc.returncode != 0:
            return proc.returncode, hook
        return (3 if hook.unverified else 0), hook
    finally:
        for s, h in old.items():
            signal.signal(s, h)


# ---------------- self-test (dry; fake children + pilot --self-test) --

def _fields(line):
    return [tok.split('=', 1)[0] for tok in line.split() if '=' in tok]


def _dead(pid):
    try:
        with open(f'/proc/{pid}/stat') as f:
            return f.read().rsplit(')', 1)[1].split()[0] == 'Z'
    except (FileNotFoundError, IndexError):
        return True


def self_test():
    py = sys.executable
    checks = []

    def check(name, cond):
        checks.append((name, bool(cond)))
        print(f'{"PASS" if cond else "FAIL"} {name}', flush=True)

    # 1. normal child: passthrough + exit propagation
    sink = []
    code, _ = run_wrapped([py, '-c', 'print("HELLO x=1", flush=True)'],
                          emitter=Emitter(sink=sink))
    check('normal_passthrough_exit0', code == 0 and sink == ['HELLO x=1'])

    # 2. pilot --self-test through the wrapper (only pilot mode run)
    sink = []
    code, _ = run_wrapped([py, PILOT, '--self-test'], backstop_s=120,
                          emitter=Emitter(sink=sink))
    check('pilot_self_test_via_wrapper',
          code == 0 and any('EXIT:0' in l for l in sink))

    # 3. backstop: whole process group killed, exact wrapper_kill
    child = ('import subprocess,sys,time;'
             'g=subprocess.Popen([sys.executable,"-c",'
             '"import time;time.sleep(60)"]);'
             'print(f"GRANDCHILD pid={g.pid}",flush=True);time.sleep(60)')
    sink = []
    code, _ = run_wrapped([py, '-c', child], segment_start_index=7,
                          backstop_s=1.0, grace_s=0.5,
                          emitter=Emitter(sink=sink))
    gpid = int(re.search(r'pid=(\d+)', sink[0]).group(1))
    for _ in range(40):
        if _dead(gpid):
            break
        time.sleep(0.05)
    kill = [l for l in sink if l.startswith('record=wrapper_kill')]
    check('backstop_exit124', code == 124)
    check('backstop_grandchild_dead', _dead(gpid))
    check('wrapper_kill_exact_fields', len(kill) == 1 and _fields(kill[0]) ==
          ['record', 'lane', 'segment_start_index', 'lane_base', 'stop',
           'elapsed_s', 'overrun_s', 'GRH', 'delta_paid', 'closes'])
    kv = dict(t.split('=', 1) for t in kill[0].split())
    check('wrapper_kill_values',
          kv['lane'] == 'P2' and kv['segment_start_index'] == '7'
          and kv['lane_base'] == '0' and kv['stop'] == 'backstop_kill'
          and kv['GRH'] == '1' and kv['delta_paid'] == '0'
          and kv['closes'] == '0' and 'log_asserts_ok' not in kill[0]
          and int(kv['elapsed_s']) >= 1
          and int(kv['overrun_s']) == max(0, int(kv['elapsed_s']) - 300)
          and not any(l.startswith('RESULT') for l in sink))

    # 3b. grandchild ignores SIGTERM, leader dies: SIGKILL sweep
    child = ('import subprocess,sys,time;'
             'g=subprocess.Popen([sys.executable,"-c",'
             '"import signal,time;'
             'signal.signal(signal.SIGTERM,signal.SIG_IGN);'
             'time.sleep(60)"]);'
             'print(f"GRANDCHILD pid={g.pid}",flush=True);time.sleep(60)')
    sink = []
    code, _ = run_wrapped([py, '-c', child], segment_start_index=0,
                          backstop_s=1.0, grace_s=0.5,
                          emitter=Emitter(sink=sink))
    gpid = int(re.search(r'pid=(\d+)', sink[0]).group(1))
    for _ in range(40):
        if _dead(gpid):
            break
        time.sleep(0.05)
    check('backstop_sigkill_sweep_term_ignoring_grandchild',
          code == 124 and _dead(gpid))

    hit = ('HIT t=12 lane=P2 candidate_ref=P2:{i} u=[{u}] v=[0,1] '
           'coords=[0] e_type=({a}, {b}) deg=5 index={i} '
           'reduction_debt=0 sha256=abc GRH=1 '
           'verified=0_spawn_R10_verifier_via_main')
    prod = lambda lines: [py, '-c', ';'.join(
        f'print({l!r},flush=True)' for l in lines)]

    # 4. verifier timeout: hard kill, exact wrapper_unverified,
    #    producer not paused (its RESULT precedes the record)
    sink = []
    code, hook = run_wrapped(
        prod([hit.format(i=3, u='1,0', a=1, b=0), 'RESULT producer done']),
        verifier_cmd=f'{py} -c "import time;time.sleep(60)"',
        verifier_cap_s=1.0, grace_s=0.5, emitter=Emitter(sink=sink))
    unv = [l for l in sink if l.startswith('record=wrapper_unverified')]
    check('verifier_timeout_exit3', code == 3 and hook.unverified == 1)
    check('wrapper_unverified_exact_fields',
          len(unv) == 1 and _fields(unv[0]) ==
          ['record', 'lane', 'candidate_ref', 'u', 'verdict', 'elapsed_s',
           'overrun_s', 'GRH', 'delta_paid', 'closes'])
    check('wrapper_unverified_values',
          'lane=verifier' in unv[0] and 'candidate_ref=P2:3' in unv[0]
          and 'u=[1,0]' in unv[0]
          and 'verdict=unverified_timeout' in unv[0]
          and 'log_asserts_ok' not in unv[0] and 'coords' not in unv[0]
          and 'e_type' not in unv[0])
    check('producer_not_paused_by_verifier',
          sink.index('RESULT producer done') < sink.index(unv[0]))

    # 5. verifier crash (nonzero, no RESULT) => unverified_crash
    sink = []
    code, _ = run_wrapped(
        prod([hit.format(i=4, u='2,0', a=0, b=1)]),
        verifier_cmd=f'{py} -c "import sys;sys.exit(7)"',
        verifier_cap_s=10, grace_s=0.5, emitter=Emitter(sink=sink))
    check('verifier_crash_unverified',
          code == 3 and any('verdict=unverified_crash' in l for l in sink))

    # 6. verifier success + dedup by exact u + H2 inputs only;
    # producer coords pass through per-HIT as T12_PRODUCER_COORDS
    # (and {producer_coords}), e_type/T12_COORDS never forwarded
    sink = []
    vcmd = (f'{py} -c "import os,sys;'
            'assert \'T12_COORDS\' not in os.environ;'
            'assert \'T12_E_TYPE\' not in os.environ;'
            'assert sys.argv[1]==os.environ[\'T12_PRODUCER_COORDS\'];'
            'print(\'RESULT lane=verifier candidate_ref=\' '
            '+ os.environ[\'T12_CANDIDATE_REF\'] '
            '+ \' u=\' + os.environ[\'T12_U\'] '
            '+ \' producer_coords=\' '
            '+ os.environ[\'T12_PRODUCER_COORDS\'] '
            '+ \' verdict=confirmed e_type=(1,0) log_asserts_ok=1\','
            'flush=True)" {producer_coords}')
    code, hook = run_wrapped(
        prod([hit.format(i=5, u='3,0', a=1, b=0).replace(
                  'coords=[0]', 'coords=[1, 0, 1, 0, 0, 0, 0]'),
              hit.format(i=6, u='3,0', a=1, b=0),   # duplicate u
              hit.format(i=7, u='4,0', a=0, b=1).replace(
                  'coords=[0]', 'coords=[0,1,0,0,0,0,0]')]),
        verifier_cmd=vcmd, verifier_cap_s=10, grace_s=0.5,
        emitter=Emitter(sink=sink))
    check('verifier_dedup_by_u', hook.spawned == ['P2:5', 'P2:7'])
    check('verifier_success_exit0',
          code == 0 and hook.unverified == 0
          and sum(l.startswith('RESULT lane=verifier') for l in sink) == 2)
    check('producer_coords_passthrough_per_hit',
          any('candidate_ref=P2:5' in l and
              'producer_coords=[1,0,1,0,0,0,0]' in l for l in sink)
          and any('candidate_ref=P2:7' in l and
                  'producer_coords=[0,1,0,0,0,0,0]' in l for l in sink))

    # 6b. HIT without coords + stale inherited env: forwarded as
    # '' (scrubbed), never the stale value, never invented
    sink = []
    os.environ['T12_PRODUCER_COORDS'] = '[9,9,9,9,9,9,9]'
    try:
        code, hook = run_wrapped(
            prod([hit.format(i=8, u='5,0', a=1, b=0).replace(
                      'coords=[0] ', '')]),
            verifier_cmd=vcmd, verifier_cap_s=10, grace_s=0.5,
            emitter=Emitter(sink=sink))
    finally:
        del os.environ['T12_PRODUCER_COORDS']
    check('producer_coords_absent_scrubs_stale_env',
          code == 0 and hook.unverified == 0
          and any('candidate_ref=P2:8' in l and
                  'producer_coords= verdict=' in l for l in sink)
          and not any('[9,9' in l for l in sink))

    # 6c. real verifier through the hook: wrong producer coords
    # now fire coords_mismatch; correct coords reach e_zero.
    # Phi7 u=[1]*7 v=[1,2] true coords [1,0,1,1,0,1,1];
    # Phi12 u=[1,0,-1,0,1] v=[-1,0,2] true coords [0,1,0,0,0,0,0]
    sha = ('b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195'
           '261d9915a1c21fb01')
    real_hit = ('HIT t=12 lane=P2 candidate_ref=P2:{i} u={u} v={v} '
                'coords={c} e_type=(1, 0) deg=6 index={i} '
                'reduction_debt=0 sha256=' + sha + ' GRH=1 '
                'verified=0_spawn_R10_verifier_via_main')
    sink = []
    code, hook = run_wrapped(
        prod([real_hit.format(i=70, u='[1,1,1,1,1,1,1]', v='[1,2]',
                              c='[0, 0, 0, 0, 0, 0, 0]'),
              real_hit.format(i=120, u='[1,0,-1,0,1]', v='[-1,0,2]',
                              c='[0, 1, 0, 0, 0, 0, 0]')]),
        verifier_cmd=(f'{py} drafts/t12_hit_verifier.py '
                      '{u} {v} {candidate_ref} {sha256}'),
        verifier_cap_s=30, grace_s=0.5, emitter=Emitter(sink=sink))
    check('real_verifier_coords_mismatch_via_hook',
          code == 0 and hook.unverified == 0 and any(
              'candidate_ref=P2:70' in l and
              'coords=[1,0,1,1,0,1,1]' in l and
              'reject_reason=coords_mismatch' in l for l in sink))
    check('real_verifier_coords_match_e_zero_via_hook',
          any('candidate_ref=P2:120' in l and
              'coords=[0,1,0,0,0,0,0]' in l and
              'reject_reason=e_zero' in l for l in sink))

    # 7. queue order: second-distinct-e_type first (pure picker)
    hook = VerifierHook(None, 1, 0.5, Emitter(sink=[]))
    hook.confirmed_e = {(1, 0)}
    hook._pending = [{'e_type': (1, 0), 'ref': 'P2:10'},
                     {'e_type': (0, 1), 'ref': 'P2:11'}]
    check('queue_second_distinct_e_first', hook._pick()['ref'] == 'P2:11')

    # 8. CLI refusals: --run without verifier choice; cap override
    for argv, name in ((['--run'], 'run_without_verifier_choice_refused'),
                       (['--run', '--verifier-manual', '--backstop-s', '9'],
                        'cap_override_refused')):
        r = subprocess.run([py, os.path.abspath(__file__)] + argv,
                           capture_output=True, text=True, timeout=30)
        check(name, r.returncode == 2)

    ok = all(c for _, c in checks)
    print(f'RESULT t12_p2_wrapper self_test checks={len(checks)} '
          f'passed={sum(c for _, c in checks)} backstop_s={BACKSTOP_S} '
          f'verifier_cap_s={VERIFIER_CAP_S} pg_kill=1 '
          f'wrapper_kill_exact=1 wrapper_unverified_exact=1 '
          f'peak_verifier_hook=1 dedup_by_u=1 '
          f'producer_coords_passthrough=T12_PRODUCER_COORDS full_run=0 '
          f'span=5/7 gap=2 GRH=1 delta_paid=0 closes=0 '
          f'EXIT:{0 if ok else 1}', flush=True)
    return 0 if ok else 1


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--self-test', action='store_true')
    ap.add_argument('--run', action='store_true')
    ap.add_argument('--start-index', type=int, default=0)
    ap.add_argument('--banked-e-type', choices=['10', '01', '11'])
    ap.add_argument('--ratification', default='')
    ap.add_argument('--verifier-cmd', default=None,
                    help="R10 verifier command; {u} {v} {candidate_ref} "
                         "{sha256} substituted (H2 inputs only), plus "
                         "{producer_coords} comparison-target metadata; "
                         "also exported as T12_PRODUCER_COORDS")
    ap.add_argument('--verifier-manual', action='store_true',
                    help='main spawns R10 verifier itself off HIT lines')
    ap.add_argument('--log', default=None,
                    help='tee log path (must not already exist)')
    a = ap.parse_args()
    if not a.run:
        return self_test()
    if bool(a.verifier_cmd) == bool(a.verifier_manual):
        print('REFUSED full_run=0 reason=exactly_one_of_'
              '--verifier-cmd_--verifier-manual_required EXIT:2',
              flush=True)
        return 2
    try:
        emitter = Emitter(log_path=a.log) if a.log else Emitter()
    except FileExistsError:
        print(f'REFUSED full_run=0 reason=log_exists path={a.log} EXIT:2',
              flush=True)
        return 2
    cmd = [sys.executable, PILOT, '--run', '--start-index',
           str(a.start_index), '--ratification', a.ratification]
    if a.banked_e_type:
        cmd += ['--banked-e-type', a.banked_e_type]
    code, _ = run_wrapped(cmd, segment_start_index=a.start_index,
                          verifier_cmd=a.verifier_cmd, emitter=emitter)
    emitter.close()
    return code


if __name__ == '__main__':
    sys.exit(main())
