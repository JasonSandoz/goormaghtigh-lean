// Compiled dual-number benchmark: does removing Python object overhead
// turn exactness into speed? Cases: scalar sensitivity, Lorenz RK4
// sensitivity, MLP JVP, full Rosenbrock gradient (expected anti-win).
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <time.h>

static double now_s(void){ struct timespec ts; clock_gettime(CLOCK_MONOTONIC,&ts); return ts.tv_sec+1e-9*ts.tv_nsec; }
static int cmp_d(const void*a,const void*b){ double x=*(const double*)a,y=*(const double*)b; return (x>y)-(x<y); }
static double median(double*v,int n){ qsort(v,n,sizeof(double),cmp_d); return v[n/2]; }
static volatile double sink;

/* ---------- 1. scalar f, derivative ---------- */
static double f_scalar(double x){ return sin(3*x)*exp(-0.5*x) + log(1+x*x)*cos(2*x) + sqrt(2+x); }
static double df_scalar(double x){
  return 3*cos(3*x)*exp(-0.5*x)-0.5*sin(3*x)*exp(-0.5*x)
       + (2*x/(1+x*x))*cos(2*x)-2*log(1+x*x)*sin(2*x) + 0.5/sqrt(2+x);
}
typedef struct{double v,d;} Dual;
static Dual d_scalar(Dual x){
  double s3=sin(3*x.v),c3=cos(3*x.v),e=exp(-0.5*x.v);
  double l=log(1+x.v*x.v),c2=cos(2*x.v),s2=sin(2*x.v),r=sqrt(2+x.v);
  Dual a={s3*e,(3*c3-0.5*s3)*e*x.d};
  Dual b={l*c2,((2*x.v/(1+x.v*x.v))*c2-2*l*s2)*x.d};
  Dual c={r,0.5/r*x.d};
  return (Dual){a.v+b.v+c.v,a.d+b.d+c.d};
}

/* ---------- 2. Lorenz RK4 sensitivity wrt x0 ---------- */
static void lorenz(const double y[3],double dy[3]){
  dy[0]=10*(y[1]-y[0]); dy[1]=y[0]*(28-y[2])-y[1]; dy[2]=y[0]*y[1]-(8.0/3)*y[2];
}
static void rk4(double y[3],double h){
  double k1[3],k2[3],k3[3],k4[3],t[3];
  lorenz(y,k1); for(int i=0;i<3;i++)t[i]=y[i]+0.5*h*k1[i];
  lorenz(t,k2); for(int i=0;i<3;i++)t[i]=y[i]+0.5*h*k2[i];
  lorenz(t,k3); for(int i=0;i<3;i++)t[i]=y[i]+h*k3[i];
  lorenz(t,k4); for(int i=0;i<3;i++)y[i]+=h/6*(k1[i]+2*k2[i]+2*k3[i]+k4[i]);
}
static double lorenz_run(double x0,int steps){ double y[3]={x0,1,1}; for(int s=0;s<steps;s++)rk4(y,0.005); return y[0]+y[1]+y[2]; }
// dual state: value + tangent, same RK4 on 6 components via Jacobian-vector in rhs
static void lorenz_dual(const double y[3],const double u[3],double dy[3],double du[3]){
  lorenz(y,dy);
  du[0]=10*(u[1]-u[0]);
  du[1]=u[0]*(28-y[2])-y[0]*u[2]-u[1];
  du[2]=u[0]*y[1]+y[0]*u[1]-(8.0/3)*u[2];
}
static double lorenz_dual_run(double x0,int steps){
  double y[3]={x0,1,1},u[3]={1,0,0},h=0.005;
  for(int s=0;s<steps;s++){
    double k1[3],k2[3],k3[3],k4[3],m1[3],m2[3],m3[3],m4[3],t[3],w[3];
    lorenz_dual(y,u,k1,m1);
    for(int i=0;i<3;i++){t[i]=y[i]+0.5*h*k1[i];w[i]=u[i]+0.5*h*m1[i];} lorenz_dual(t,w,k2,m2);
    for(int i=0;i<3;i++){t[i]=y[i]+0.5*h*k2[i];w[i]=u[i]+0.5*h*m2[i];} lorenz_dual(t,w,k3,m3);
    for(int i=0;i<3;i++){t[i]=y[i]+h*k3[i];w[i]=u[i]+h*m3[i];}         lorenz_dual(t,w,k4,m4);
    for(int i=0;i<3;i++){y[i]+=h/6*(k1[i]+2*k2[i]+2*k3[i]+k4[i]); u[i]+=h/6*(m1[i]+2*m2[i]+2*m3[i]+m4[i]);}
  }
  sink+=y[0]+y[1]+y[2];
  return u[0]+u[1]+u[2];
}

/* ---------- 3. MLP JVP 64->64->64 tanh ---------- */
#define N 64
static double W1[N][N],W2[N][N],b1[N],b2[N],xin[N],vin[N];
static void mlp_init(void){ srand(42); for(int i=0;i<N;i++){b1[i]=0.01*(rand()%100-50);b2[i]=0.01*(rand()%100-50);xin[i]=0.02*(rand()%100-50);vin[i]=0.02*(rand()%100-50);for(int j=0;j<N;j++){W1[i][j]=0.02*(rand()%100-50);W2[i][j]=0.02*(rand()%100-50);}} }
static void mlp(const double x[N],double out[N]){
  double h[N]; for(int i=0;i<N;i++){double s=b1[i];for(int j=0;j<N;j++)s+=W1[i][j]*x[j];h[i]=tanh(s);}
  for(int i=0;i<N;i++){double s=b2[i];for(int j=0;j<N;j++)s+=W2[i][j]*h[j];out[i]=s;}
}
static void mlp_jvp(double out[N],double dout[N]){
  double h[N],dh[N];
  for(int i=0;i<N;i++){double s=b1[i],ds=0;for(int j=0;j<N;j++){s+=W1[i][j]*xin[j];ds+=W1[i][j]*vin[j];}h[i]=tanh(s);dh[i]=(1-h[i]*h[i])*ds;}
  for(int i=0;i<N;i++){double s=b2[i],ds=0;for(int j=0;j<N;j++){s+=W2[i][j]*h[j];ds+=W2[i][j]*dh[j];}out[i]=s;dout[i]=ds;}
}

/* ---------- 4. Rosenbrock full gradient n=128 ---------- */
#define M 128
static double rosen(const double x[M]){ double s=0; for(int i=0;i<M-1;i++){double a=x[i+1]-x[i]*x[i],b=1-x[i];s+=100*a*a+b*b;} return s; }
static void rosen_grad_analytic(const double x[M],double g[M]){
  for(int i=0;i<M;i++)g[i]=0;
  for(int i=0;i<M-1;i++){double a=x[i+1]-x[i]*x[i]; g[i]+=-400*x[i]*a-2*(1-x[i]); g[i+1]+=200*a;}
}
static void rosen_grad_dual(const double x[M],double g[M]){
  for(int k=0;k<M;k++){ double s=0,ds=0;
    for(int i=0;i<M-1;i++){ double a=x[i+1]-x[i]*x[i]; double da=(i+1==k?1:0)-2*x[i]*(i==k?1:0); double b=1-x[i],db=(i==k?-1:0); s+=100*a*a+b*b; ds+=200*a*da+2*b*db; }
    sink+=s; g[k]=ds; }
}

#define REPS 15
int main(void){
  double t[REPS];
  /* 1 scalar */
  int K=2000000; double x=0.7, truth=df_scalar(x);
  for(int r=0;r<REPS;r++){double t0=now_s(),acc=0;for(int i=0;i<K;i++){Dual d=d_scalar((Dual){x+1e-9*i,1});acc+=d.d;}t[r]=now_s()-t0;sink+=acc;}
  double dual1=median(t,REPS);
  double h=1e-6;
  for(int r=0;r<REPS;r++){double t0=now_s(),acc=0;for(int i=0;i<K;i++){double xx=x+1e-9*i;acc+=(f_scalar(xx+h)-f_scalar(xx-h))/(2*h);}t[r]=now_s()-t0;sink+=acc;}
  double fd1=median(t,REPS);
  double err_dual=fabs(d_scalar((Dual){x,1}).d-truth);
  double err_fd=fabs((f_scalar(x+h)-f_scalar(x-h))/(2*h)-truth);
  printf("1 scalar deriv: dual %.1f ns err %.2e | central FD %.1f ns err %.2e | dual/FD time %.2fx\n",dual1/K*1e9,err_dual,fd1/K*1e9,err_fd,dual1/fd1);

  /* 2 Lorenz, reference tangent = dual itself; FD error vs dual */
  int steps=2000; double ref=lorenz_dual_run(1.0,steps);
  double hh=1e-6, fd_ref=(lorenz_run(1+hh,steps)-lorenz_run(1-hh,steps))/(2*hh);
  int K2=2000;
  for(int r=0;r<REPS;r++){double t0=now_s(),acc=0;for(int i=0;i<K2;i++)acc+=lorenz_dual_run(1.0+1e-9*i,steps);t[r]=now_s()-t0;sink+=acc;}
  double dual2=median(t,REPS);
  for(int r=0;r<REPS;r++){double t0=now_s(),acc=0;for(int i=0;i<K2;i++){double xx=1.0+1e-9*i;acc+=(lorenz_run(xx+hh,steps)-lorenz_run(xx-hh,steps))/(2*hh);}t[r]=now_s()-t0;sink+=acc;}
  double fd2=median(t,REPS);
  printf("2 Lorenz RK4 sensitivity (%d steps): dual %.1f us | central FD %.1f us | dual/FD %.2fx | FD rel err vs dual %.2e\n",steps,dual2/K2*1e6,fd2/K2*1e6,dual2/fd2,fabs(fd_ref-ref)/fabs(ref));

  /* 3 MLP JVP */
  mlp_init(); double out[N],dout[N],op[N],om[N],xp[N],xm[N];
  mlp_jvp(out,dout);
  double h3=1e-6; for(int i=0;i<N;i++){xp[i]=xin[i]+h3*vin[i];xm[i]=xin[i]-h3*vin[i];} mlp(xp,op); mlp(xm,om);
  double maxerr=0; for(int i=0;i<N;i++){double e=fabs((op[i]-om[i])/(2*h3)-dout[i]); if(e>maxerr)maxerr=e;}
  int K3=20000;
  for(int r=0;r<REPS;r++){double t0=now_s();for(int i=0;i<K3;i++){xin[0]+=1e-12;mlp_jvp(out,dout);sink+=dout[0];}t[r]=now_s()-t0;}
  double dual3=median(t,REPS);
  for(int r=0;r<REPS;r++){double t0=now_s();for(int i=0;i<K3;i++){xin[0]+=1e-12;for(int j=0;j<N;j++){xp[j]=xin[j]+h3*vin[j];xm[j]=xin[j]-h3*vin[j];}mlp(xp,op);mlp(xm,om);sink+=(op[0]-om[0])/(2*h3);}t[r]=now_s()-t0;}
  double fd3=median(t,REPS);
  printf("3 MLP 64-64-64 JVP: dual %.2f us | central FD %.2f us | dual/FD %.2fx | FD max err vs dual %.2e\n",dual3/K3*1e6,fd3/K3*1e6,dual3/fd3,maxerr);

  /* 4 Rosenbrock gradient */
  double xr[M],g1[M],g2[M]; for(int i=0;i<M;i++)xr[i]=0.5+0.001*i;
  rosen_grad_analytic(xr,g1); rosen_grad_dual(xr,g2);
  double gerr=0; for(int i=0;i<M;i++){double e=fabs(g1[i]-g2[i]); if(e>gerr)gerr=e;}
  int K4=20000;
  for(int r=0;r<REPS;r++){double t0=now_s();for(int i=0;i<K4;i++){xr[0]+=1e-12;rosen_grad_dual(xr,g2);sink+=g2[0];}t[r]=now_s()-t0;}
  double dual4=median(t,REPS);
  for(int r=0;r<REPS;r++){double t0=now_s();for(int i=0;i<K4;i++){xr[0]+=1e-12;rosen_grad_analytic(xr,g1);sink+=g1[0];}t[r]=now_s()-t0;}
  double an4=median(t,REPS);
  printf("4 Rosenbrock n=128 full gradient: dual-per-coordinate %.2f us | analytic/reverse %.3f us | dual/analytic %.1fx | max grad diff %.2e\n",dual4/K4*1e6,an4/K4*1e6,dual4/an4,gerr);
  printf("sink=%g\n",sink);
  return 0;
}
