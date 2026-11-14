import 'dart:io';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

final ValueNotifier<int> chaysaMascotSignal=ValueNotifier<int>(0);

class Chaysa3DMascot extends StatefulWidget {
  const Chaysa3DMascot({super.key,this.width=112,this.height=140});
  final double width,height;
  @override State<Chaysa3DMascot> createState()=>_Chaysa3DMascotState();
}
class _Chaysa3DMascotState extends State<Chaysa3DMascot>{
  WebViewController? controller;
  bool ready=false;
  static final bool _testMode=Platform.environment.containsKey('FLUTTER_TEST');
  @override void initState(){
    super.initState();
    if(_testMode)return;
    chaysaMascotSignal.addListener(react);
    controller=WebViewController()..setJavaScriptMode(JavaScriptMode.unrestricted)..setBackgroundColor(Colors.transparent);
    controller!.loadHtmlString(scene).then((_)=>ready=true);
  }
  void react(){final web=controller;if(ready&&web!=null)web.runJavaScript('window.chaysaReact && window.chaysaReact();').catchError((_){});}
  @override void dispose(){if(!_testMode)chaysaMascotSignal.removeListener(react);super.dispose();}
  @override Widget build(BuildContext context){
    if(_testMode||controller==null)return SizedBox(width:widget.width,height:widget.height);
    return SizedBox(width:widget.width,height:widget.height,child:IgnorePointer(child:WebViewWidget(controller:controller!)));
  }
}

const String scene=r'''<!doctype html><html><head><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1"><style>html,body{margin:0;width:100%;height:100%;overflow:hidden;background:transparent}canvas{width:100%;height:100%;display:block}</style></head><body><canvas id="c"></canvas><script>
(()=>{const c=document.getElementById('c'),g=c.getContext('webgl',{alpha:true,antialias:true});if(!g)return;
const V='attribute vec3 p;attribute vec3 n;uniform mat4 m;uniform mat4 vp;varying vec3 N;void main(){N=normalize(mat3(m)*n);gl_Position=vp*m*vec4(p,1.0);}',F='precision mediump float;uniform vec4 col;varying vec3 N;void main(){float l=.55+.45*max(dot(normalize(N),normalize(vec3(-.4,.8,.6))),0.0);gl_FragColor=vec4(col.rgb*l,col.a);}';
function sh(t,s){let x=g.createShader(t);g.shaderSource(x,s);g.compileShader(x);return x;}let pr=g.createProgram();g.attachShader(pr,sh(g.VERTEX_SHADER,V));g.attachShader(pr,sh(g.FRAGMENT_SHADER,F));g.linkProgram(pr);g.useProgram(pr);
let P=g.getAttribLocation(pr,'p'),N=g.getAttribLocation(pr,'n'),M=g.getUniformLocation(pr,'m'),VP=g.getUniformLocation(pr,'vp'),COL=g.getUniformLocation(pr,'col');g.enable(g.DEPTH_TEST);g.enable(g.BLEND);g.blendFunc(g.SRC_ALPHA,g.ONE_MINUS_SRC_ALPHA);
function mesh(a,b,ix){let v=g.createBuffer();g.bindBuffer(g.ARRAY_BUFFER,v);g.bufferData(g.ARRAY_BUFFER,new Float32Array(a.concat(b)),g.STATIC_DRAW);let e=g.createBuffer();g.bindBuffer(g.ELEMENT_ARRAY_BUFFER,e);g.bufferData(g.ELEMENT_ARRAY_BUFFER,new Uint16Array(ix),g.STATIC_DRAW);return{v,e,n:ix.length,o:a.length*4};}
function sph(L=16,S=20){let a=[],b=[],ix=[];for(let y=0;y<=L;y++)for(let x=0;x<=S;x++){let q=y/L*Math.PI,t=x/S*2*Math.PI,X=Math.sin(q)*Math.cos(t),Y=Math.cos(q),Z=Math.sin(q)*Math.sin(t);a.push(X,Y,Z);b.push(X,Y,Z);}for(let y=0;y<L;y++)for(let x=0;x<S;x++){let k=y*(S+1)+x;ix.push(k,k+S+1,k+1,k+1,k+S+1,k+S+2);}return mesh(a,b,ix);}
function cyl(top,bottom,S=24){let a=[],b=[],ix=[];for(let y=0;y<=1;y++)for(let x=0;x<=S;x++){let t=x/S*2*Math.PI,r=bottom+(top-bottom)*y,X=Math.cos(t),Z=Math.sin(t);a.push(r*X,y-.5,r*Z);b.push(X,bottom-top,Z);}for(let y=0;y<1;y++)for(let x=0;x<S;x++){let k=y*(S+1)+x;ix.push(k,k+S+1,k+1,k+1,k+S+1,k+S+2);}return mesh(a,b,ix);}
function tor(R=.5,r=.08,S=32,T=10){let a=[],b=[],ix=[];for(let i=0;i<=S;i++)for(let j=0;j<=T;j++){let u=i/S*2*Math.PI,v=j/T*2*Math.PI,X=(R+r*Math.cos(v))*Math.cos(u),Y=(R+r*Math.cos(v))*Math.sin(u),Z=r*Math.sin(v);a.push(X,Y,Z);b.push(Math.cos(v)*Math.cos(u),Math.cos(v)*Math.sin(u),Math.sin(v));}for(let i=0;i<S;i++)for(let j=0;j<T;j++){let k=i*(T+1)+j;ix.push(k,k+T+1,k+1,k+1,k+T+1,k+T+2);}return mesh(a,b,ix);}
const ball=sph(),cup=cyl(.68,.53),limb=cyl(.11,.09),shoe=sph(),handle=tor(.5,.1),rim=tor(.6,.035),plate=sph(10,20);
function I(){return new Float32Array([1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1]);}
function mul(a,b){let o=new Float32Array(16);for(let c=0;c<4;c++)for(let r=0;r<4;r++)o[c*4+r]=a[r]*b[c*4]+a[4+r]*b[c*4+1]+a[8+r]*b[c*4+2]+a[12+r]*b[c*4+3];return o;}
function T(x,y,z){let m=I();m[12]=x;m[13]=y;m[14]=z;return m;}function S(x,y,z){let m=I();m[0]=x;m[5]=y;m[10]=z;return m;}function Y(a){let m=I(),c=Math.cos(a),s=Math.sin(a);m[0]=c;m[2]=-s;m[8]=s;m[10]=c;return m;}function Z(a){let m=I(),c=Math.cos(a),s=Math.sin(a);m[0]=c;m[1]=s;m[4]=-s;m[5]=c;return m;}
function proj(f,asp,n,far){let q=1/Math.tan(f/2),m=new Float32Array(16);m[0]=q/asp;m[5]=q;m[10]=(far+n)/(n-far);m[11]=-1;m[14]=2*far*n/(n-far);return m;}
function draw(o,m,col,vp){g.bindBuffer(g.ARRAY_BUFFER,o.v);g.enableVertexAttribArray(P);g.vertexAttribPointer(P,3,g.FLOAT,false,0,0);g.enableVertexAttribArray(N);g.vertexAttribPointer(N,3,g.FLOAT,false,0,o.o);g.bindBuffer(g.ELEMENT_ARRAY_BUFFER,o.e);g.uniformMatrix4fv(M,false,m);g.uniformMatrix4fv(VP,false,mul(vp,m));g.uniform4fv(COL,col);g.drawElements(g.TRIANGLES,o.n,g.UNSIGNED_SHORT,0);}
const C={ivory:[1,.94,.91,1],coral:[.91,.24,.39,1],pink:[.96,.65,.66,1],lav:[.72,.63,.85,1],burg:[.28,.13,.23,1],white:[1,1,1,1]};
let tap=-99999;window.chaysaReact=()=>tap=performance.now();c.addEventListener('click',window.chaysaReact);
function frame(t){let w=c.clientWidth,h=c.clientHeight,d=devicePixelRatio||1;if(c.width!==Math.round(w*d)||c.height!==Math.round(h*d)){c.width=Math.round(w*d);c.height=Math.round(h*d);}g.viewport(0,0,c.width,c.height);g.clearColor(0,0,0,0);g.clear(g.COLOR_BUFFER_BIT|g.DEPTH_BUFFER_BIT);
let s=t/1000,cy=s%20,mode=cy<7?'idle':cy<11?'wave':cy<15?'turn':'dance',k=mode==='idle'?cy:mode==='wave'?cy-7:mode==='turn'?cy-11:cy-15;if(t-tap<1400){mode='wave';k=(t-tap)/1000;}
let bob=.04*Math.sin(s*2)+(mode==='dance'?.07*Math.abs(Math.sin(k*5)):0),yaw=mode==='turn'?k/4*Math.PI*2:mode==='dance'?.18*Math.sin(k*4):.06*Math.sin(s),root=mul(mul(T(0,1+bob,0),Y(yaw)),T(0,-1,0)),vp=mul(proj(.62,c.width/Math.max(1,c.height),.1,30),T(0,-1.12,-4.1));
let ar=mode==='wave'?-.95+.5*Math.sin(k*7):mode==='dance'?-.48*Math.sin(k*5):.1*Math.sin(s*1.6),al=mode==='dance'?.5*Math.sin(k*5+Math.PI):.1*Math.sin(s*1.7),lr=mode==='dance'?.4*Math.sin(k*5):.04*Math.sin(s),ll=mode==='dance'?.4*Math.sin(k*5+Math.PI):-.04*Math.sin(s);
function D(o,m,col){draw(o,m,col,vp);}D(plate,mul(root,mul(T(0,.52,0),S(.76,.09,.6))),C.lav);D(cup,mul(root,mul(T(0,1.13,0),S(.68,.52,.58))),C.ivory);D(rim,mul(root,mul(T(0,1.63,0),S(.68,.1,.58))),C.coral);D(handle,mul(root,mul(mul(T(.66,1.18,0),Y(Math.PI/2)),S(.4,.39,.4))),C.lav);
function A(side,a){let p=mul(root,T(side*.53,1.3,0)),r=Z((side>0?-.78:.78)+a);D(limb,mul(p,mul(r,mul(T(0,.22,0),S(.85,.55,.85)))),C.pink);D(ball,mul(p,mul(r,mul(T(0,.48,.01),S(.15,.15,.14)))),C.ivory);}A(-1,al);A(1,ar);
function L(side,a){let p=mul(root,T(side*.24,.67,0)),r=Z(a);D(limb,mul(p,mul(r,mul(T(0,-.18,0),S(.72,.72,.72)))),C.lav);D(shoe,mul(p,mul(r,mul(T(.04,-.42,.07),S(.23,.13,.28)))),C.burg);}L(-1,ll);L(1,lr);
for(let x of [-.19,.19]){D(ball,mul(root,mul(T(x,1.28,.535),S(.065,.09,.045))),C.burg);D(ball,mul(root,mul(T(x-.018,1.31,.575),S(.018,.024,.012))),C.white);}
for(let x of [-.32,.32])D(ball,mul(root,mul(T(x,1.02,.5),S(.105,.055,.035))),C.pink);
for(let i=0;i<7;i++){let x=(i-3)*.045,y=.91+.055*Math.pow((i-3)/3,2);D(ball,mul(root,mul(T(x,y,.545),S(.027,.027,.022))),C.burg);}
requestAnimationFrame(frame);}requestAnimationFrame(frame);
})();
</script></body></html>''';