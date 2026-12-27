typedef void* H;
extern H (*pGetDC)(H); extern int (*pReleaseDC)(H,H); extern int (*pGetDeviceCaps)(H,int);
/* Only an untouched default size is scaled; a size the player chose is kept. */
#ifdef CHESS
enum{IW=800,IH=496};
#else
extern int vIW,vIH;
#define IW vIW
#define IH vIH
#endif
void fit(int*x,int*y,int*w,int*h){
#ifdef TEST
  *w=IW;*h=IH;
#endif
  int base; if(*w==IW&&*h==IH) base=96; else if(*w==IW*2&&*h==IH*2) base=192; else return;
  H d=pGetDC(0); int dpi=pGetDeviceCaps(d,88), sw=pGetDeviceCaps(d,8), sh=pGetDeviceCaps(d,10); pReleaseDC(0,d);
  if(dpi<=base) return;
  int nw=*w*dpi/base, nh=*h*dpi/base, mw=sw*9/10, mh=sh*8/10;
  if(nw>mw){nh=nh*mw/nw;nw=mw;} if(nh>mh){nw=nw*mh/nh;nh=mh;}
  if(nw<=*w||nh<=*h) return;
  int none=(int)0x80000000;
  if(*x!=none){int n=*x-(nw-*w)/2; if(*x>=0&&n<0)n=0; *x=n;}
  if(*y!=none){int n=*y-(nh-*h)/2; if(*y>=0&&n<0)n=0; *y=n;}
  *w=nw;*h=nh;
}
