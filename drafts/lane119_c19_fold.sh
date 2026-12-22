#!/usr/bin/env bash
# lane119 canonical log fold — APPLY-READY, for coordinator only.
# Supersedes lane118 fold: adds lane118-cont 27/34 + lane119 28.
# Pattern: byte-identical cp lane log -> drafts/crack102_cell<N>_half<H>.log
# State at lane119 (2026-12-22, head e40beb8): canonical bank 48 RESULTs;
#   lane115 21/29 already folded (verify no-op); lane116 22/31,
#   lane117 25/32, lane118 26/33+27/34, lane119 28 targets MISSING.
# Safety: never overwrites; aborts on any sha conflict.
# Run from repo root: bash drafts/lane119_c19_fold.sh
set -euo pipefail
fold() {
  local src="$1" dst="$2" want="$3" got
  got="$(sha256sum "$src" | cut -d' ' -f1)"
  if [ "$got" != "$want" ]; then echo "ABORT source sha mismatch: $src got=$got want=$want" >&2; exit 1; fi
  if [ -e "$dst" ]; then
    local dgot; dgot="$(sha256sum "$dst" | cut -d' ' -f1)"
    if [ "$dgot" = "$want" ]; then echo "OK already-folded $dst sha256=$want";
    else echo "ABORT target exists with different sha: $dst got=$dgot want=$want" >&2; exit 1; fi
  else cp "$src" "$dst"; echo "COPIED cp $src $dst"; fi
  [ "$(sha256sum "$dst" | cut -d' ' -f1)" = "$want" ] || { echo "ABORT post-copy sha mismatch $dst" >&2; exit 1; }
}
fold drafts/lane115_c19_cell21_half0.log drafts/crack102_cell21_half0.log e7202a3731dd9d281f336e4bdc72b51e2d03ca4177ed3ff8de0a9aa961863ab4
fold drafts/lane115_c19_cell21_half1.log drafts/crack102_cell21_half1.log 8e1575d670c3cd78f864e927a5a69271903ade64ac96a2afcf60be1ae052a3a9
fold drafts/lane115_c19_cell29_half0.log drafts/crack102_cell29_half0.log 876a9e18e45245b3fc254c05e9ce99b4412121e6809f900b51fda563a43d0a88
fold drafts/lane115_c19_cell29_half1.log drafts/crack102_cell29_half1.log 82740148c42a6eac50b1c4a41713c721ae511fba9e67559c2e349c1f0c6c26d8
fold drafts/lane116_c19_cell22_half0.log drafts/crack102_cell22_half0.log 4acb83c21cb0635d76b624b83befde6160aab7c139cbd294210aaeb84526b503
fold drafts/lane116_c19_cell22_half1.log drafts/crack102_cell22_half1.log 2914eb9774f3901d7200dddface4d529553116ef840ae468df82a1c2fef881ba
fold drafts/lane116_c19_cell31_half0.log drafts/crack102_cell31_half0.log 77e1ca3bda897b967cafd5dbd0de2117f8fe67fb7553fb578d2c19e338ab8f53
fold drafts/lane116_c19_cell31_half1.log drafts/crack102_cell31_half1.log ee364fe48724cec80901f353485595ba2f62f4525bb92c22eb792c8ee2a22282
fold drafts/lane117_c19_cell25_half0.log drafts/crack102_cell25_half0.log c6ad7a699fafacdb4fa2d2191a235cfe9ec7c1a114744bf7cf61e7ca18e07eb3
fold drafts/lane117_c19_cell25_half1.log drafts/crack102_cell25_half1.log 79ad430182514bfef0df85eb873ef38c1de1004a41901dd90aafbca17bdd0ba8
fold drafts/lane117_c19_cell32_half0.log drafts/crack102_cell32_half0.log 4be5cc2c234b1e306c78efaffaa969ea6ad6ab1771439e89dc88e986b14af5d2
fold drafts/lane117_c19_cell32_half1.log drafts/crack102_cell32_half1.log 1d5ca450586e37dc53a157ca2e0f3a7d8e234474854f5f337e0befa95da61bf0
fold drafts/lane118_c19_cell26_half0.log drafts/crack102_cell26_half0.log 39d75a385cedd7ade96b88e4bdfab2ac74a22ed397e3981bed556271d2f2b352
fold drafts/lane118_c19_cell26_half1.log drafts/crack102_cell26_half1.log 8ee2fc856365f9bc4f9d85d629ce4b81604a2e23841329aa0b553fefca0b9118
fold drafts/lane118_c19_cell27_half0.log drafts/crack102_cell27_half0.log de0912b9a22e29cd4dd6536439d7940d48474e5bd9b6dca1a8c7e5c85acdaaf2
fold drafts/lane118_c19_cell27_half1.log drafts/crack102_cell27_half1.log 4b8f4bba0beb702a4eae77d4bf3ba424e8f278cda8cc021ef8e1367ca95188cf
fold drafts/lane118_c19_cell33_half0.log drafts/crack102_cell33_half0.log db32d7ba6829139dc28f665d434f4af9784c22181a16d1f6c65875d847f60dc6
fold drafts/lane118_c19_cell33_half1.log drafts/crack102_cell33_half1.log 3eb87150a246e1b5cd3829800ad9b6b90507e66a4b5d55c6b07a636022145644
fold drafts/lane118_c19_cell34_half0.log drafts/crack102_cell34_half0.log 4f384e4e4ed3fcbd144068d508b58ddccb765a5e2a8dd87e53a0036a8bf08e29
fold drafts/lane118_c19_cell34_half1.log drafts/crack102_cell34_half1.log de0bc68ba0399a9d0367ba4ca8b6fbb566c93ec0a1b20e86940b20adb9539aee
fold drafts/lane119_c19_cell28_half0.log drafts/crack102_cell28_half0.log 21db8a49717409ea342ca9461dd252f79353a7456ddae11ef44325546cf37a40
fold drafts/lane119_c19_cell28_half1.log drafts/crack102_cell28_half1.log dbf4eb924d22667eaa7941bc3a52a66ea8f3fbcd48e28a6f05b2a40f53af0e79
echo "FOLD DONE: canonical bank should now read 66/72 half-lanes"
grep -h '^RESULT' drafts/crack102_cell*_half*.log | wc -l
