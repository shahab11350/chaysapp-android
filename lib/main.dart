import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main()=>runApp(const ChaysaApp());
const forest=Color(0xFF173B2B), green=Color(0xFF244B37), gold=Color(0xFFB99B55), paper=Color(0xFFF7F5EF), ink=Color(0xFF26372B), muted=Color(0xFF777777);
const site='https://chaysa.up.railway.app/';
const orderUrl='${site}products.html#products';
const questionApi='https://black-mud-3a10.faryadereza.workers.dev/';
const tracks=['c5f7a061-299b-4b1d-a8f4-06743f2aa292','bd6ae157-548b-4b59-a459-7a4b30d97352','69996b36-0658-42e4-8955-d05a9247e799','54319a6b-bb2b-4d49-a1bc-6e04ef23f887'];

class ChaysaApp extends StatelessWidget { const ChaysaApp({super.key}); @override Widget build(BuildContext c)=>MaterialApp(title:'چایسا',debugShowCheckedModeBanner:false,theme:ThemeData(useMaterial3:true,scaffoldBackgroundColor:paper,colorScheme:ColorScheme.fromSeed(seedColor:forest,primary:forest),appBarTheme:const AppBarTheme(backgroundColor:forest,foregroundColor:Colors.white),inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.all(Radius.circular(13))))),home:const MainShell()); }

class Product { const Product(this.category,this.name,this.code,this.price); final String category,name,code; final int price; String get priceText=>'${price.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'),(_)=>',')} تومان'; }
const rawCatalog='''چای|چای نارگیل کیسه‌ای|1401008|479000
چای|چای کوهی|1401029|745000
چای|چای سبز و رزماری|1401034|799000
چای|چای ماسالا|1403001|890000
چای|چای کرن‌بری کیسه‌ای|1401025|639000
چای|چای سبز و زیره کیسه‌ای|1401018|597000
چای|چای سیلان و گل محمدی|1401028|1100000
چای|چای اولانگ|1401026|1330000
چای|چای سبز کیسه‌ای|1401017|239000
چای|چای بهارنارنج کیسه‌ای|1401016|529000
چای|چای سفید|1401022|879000
چای|مخلوط چای سفید و سبز|1401021|849000
چای|چای زعفرانی کیسه‌ای|1401014|877000
چای|مخلوط چای سیاه و گیاه به‌لیمو|1401020|1147000
چای|چای معطر وانیل کیسه‌ای|1401010|449000
چای|مخلوط چای سبز و گیاه نعناع‌فلفلی|1401019|779000
چای|چای سبز|1401013|599000
چای|چای ترش کیسه‌ای|1401011|459700
چای|چای سیاه کله‌مورچه|1401012|1190000
چای|چای بلوبری کیسه‌ای|1401009|574900
چای|چای معجون زعفرانی کیسه‌ای|1401005|890000
چای|چای زنجبیل کیسه‌ای|1401006|419000
چای|چای کلاسیک کیسه‌ای با عطر برگاموت|1401004|249000
چای|چای هل کیسه‌ای|1401002|629000
دمنوش|دمنوش آکاکلد هرب 012|1402014|697000
دمنوش|دمنوش به 013|1402012|495000
دمنوش|دمنوش ژینگو 011|1402011|897000
دمنوش|دمنوش فنل فیت هرب 015|1402013|579000
دمنوش|دمنوش هیکلد هرب 014|1402015|669000
دمنوش|دمنوش زیرفون 007|1402008|639000
دمنوش|دمنوش میوه‌های قرمز 008|1402007|979000
دمنوش|دمنوش انرژی‌زا 002|1402005|679000
دمنوش|دمنوش آرامش 001|1402004|599000
دمنوش|دمنوش آویشن 004|1402003|549000
دمنوش|دمنوش بابونه 005|1402002|379000
دمنوش|دمنوش گزنه 003|1402001|359000
دمنوش|دمنوش میوه‌های استوایی|1402017|1749000
دمنوش|دمنوش فلفل|1402016|1470000
ادویه|ادویه سوسیس|41090|550000
ادویه|ادویه همبرگر|41089|630000
ادویه|ادویه فلافل|41088|274700
ادویه|ادویه پلویی|41079|570000
ادویه|ادویه مراکشی|41096|497000
ادویه|ادویه فرانسوی|41095|590000
ادویه|ادویه جوجه‌کباب|41073|399700
ادویه|ادویه تندوری|41072|439000
ادویه|ادویه مکزیکی (تاکو)|41091|279700''';
List<Product> fallbackCatalog()=>rawCatalog.split('\n').map((l){final p=l.split('|');return Product(p[0],p[1],p[2],int.parse(p[3]));}).toList();
String fa(String s)=>s.replaceAll('0','۰').replaceAll('1','۱').replaceAll('2','۲').replaceAll('3','۳').replaceAll('4','۴').replaceAll('5','۵').replaceAll('6','۶').replaceAll('7','۷').replaceAll('8','۸').replaceAll('9','۹');
String jalaliDate(DateTime d){final md=[0,31,59,90,120,151,181,212,243,273,304,334];var gy=d.year;var jy=0;if(gy>1600){jy=979;gy-=1600;}else{jy=0;gy-=621;}final gy2=d.month>2?gy+1:gy;var days=365*gy+(gy2+3)~/4-(gy2+99)~/100+(gy2+399)~/400-80+d.day+md[d.month-1];jy+=33*(days~/12053);days%=12053;jy+=4*(days~/1461);days%=1461;if(days>365){jy+=(days-1)~/365;days=(days-1)%365;}final jm=days<186?1+days~/31:7+(days-186)~/30;final jd=days<186?1+days%31:1+(days-186)%30;return fa('$jy/${jm.toString().padLeft(2,'0')}/${jd.toString().padLeft(2,'0')}');}
Future<void> openUrl(String s) async { await launchUrl(Uri.parse(s),mode:LaunchMode.externalApplication); }

class MainShell extends StatefulWidget { const MainShell({super.key}); @override State<MainShell> createState()=>_MainShellState(); }
class _MainShellState extends State<MainShell>{
 int tab=0,track=0; String category='همه',query=''; List<Product> products=fallbackCatalog(); bool synced=false,showMore=false; DateTime now=DateTime.now(); late Timer timer;
 @override void initState(){super.initState();timer=Timer.periodic(const Duration(seconds:1),(_){if(mounted)setState(()=>now=DateTime.now());});sync();}
 @override void dispose(){timer.cancel();super.dispose();}
 Future<void> sync()async{final h=HttpClient()..connectionTimeout=const Duration(seconds:8);try{final req=await h.getUrl(Uri.parse('${site}products.html'));final res=await req.close().timeout(const Duration(seconds:12));if(res.statusCode!=200)return;final html=await res.transform(utf8.decoder).join();final found=<Product>[];for(final c in RegExp(r'<details class="card category-card">([\s\S]*?)</details>').allMatches(html)){final b=c.group(1)!;final cat=RegExp(r'<h3>(.*?)</h3>').firstMatch(b)?.group(1)??'';for(final m in RegExp(r'<div class="product-row">\s*<img[^>]*>\s*<div class="product-info">\s*<strong>(.*?)</strong>\s*<small>شناسه کالا:\s*(.*?)</small>\s*</div>\s*<b class="product-price">([^<]+)</b>\s*</div>').allMatches(b)){final price=int.tryParse(m.group(3)!.replaceAll(RegExp(r'[^0-9]'),''))??0;if(price>0)found.add(Product(cat,m.group(1)!,m.group(2)!,price));}}if(found.isNotEmpty&&mounted)setState((){products=found;synced=true;});}catch(_){}finally{h.close(force:true);}}
 List<Product> get visible=>products.where((p)=>(category=='همه'||p.category==category)&&(query.isEmpty||p.name.contains(query)||p.code.contains(query)||p.category.contains(query))).toList();
 void push(Widget p)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>p));
 @override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:Row(children:[Image.asset('assets/chaysa_logo.png',width:92,height:44),const SizedBox(width:6),const Text('چایسا',style:TextStyle(fontSize:15,fontWeight:FontWeight.bold))]),actions:[SizedBox(width:172,child:Padding(padding:const EdgeInsets.symmetric(vertical:7),child:TextField(textDirection:TextDirection.rtl,onChanged:(v)=>setState(()=>query=v),onSubmitted:(_)=>setState(()=>tab=1),decoration:InputDecoration(hintText:'جست‌وجو',prefixIcon:const Icon(Icons.search,size:20),contentPadding:const EdgeInsets.symmetric(vertical:0,horizontal:8),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(22),borderSide:BorderSide.none)))))]),body:IndexedStack(index:tab,children:[home(),productList()]),bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),backgroundColor:Colors.white,indicatorColor:const Color(0xFFE7DFC9),destinations:const [NavigationDestination(icon:Icon(Icons.home_outlined),label:'خانه'),NavigationDestination(icon:Icon(Icons.shopping_bag_outlined),label:'محصولات')]))); 
 Widget home()=>ListView(padding:const EdgeInsets.all(16),children:[
  Row(mainAxisAlignment:MainAxisAlignment.center,children:[_calendarFace(),const SizedBox(width:16),_analogClock()]),
  const SizedBox(height:18),
  Image.asset('assets/chaysa_logo.png',height:82,fit:BoxFit.contain),
  const SizedBox(height:10),
  const Text('از عطر چای و دمنوش تا طعم دل‌نشین ادویه؛ چایسا فروشگاهی برای طعم‌های تازه و انتخابی آگاهانه است.',textAlign:TextAlign.center,style:TextStyle(fontSize:16,height:2,color:forest,fontWeight:FontWeight.w600)),
  const SizedBox(height:22),
  FilledButton.icon(onPressed:()=>setState(()=>tab=1),icon:const Icon(Icons.shopping_bag_outlined),label:const Text('مشاهده محصولات')),
  const SizedBox(height:10),
  OutlinedButton.icon(onPressed:()=>setState(()=>showMore=!showMore),icon:Icon(showMore?Icons.expand_less:Icons.expand_more),label:const Text('امکانات بیشتر')),
  AnimatedCrossFade(duration:const Duration(milliseconds:220),crossFadeState:showMore?CrossFadeState.showFirst:CrossFadeState.showSecond,firstChild:Column(children:[
   _more(Icons.card_giftcard,'دعوت دوستان',()=>push(const InvitePage())),
   _more(Icons.question_answer,'پرسش و پاسخ',()=>push(const QuestionPage())),
   _more(Icons.storefront,'درباره ما',()=>push(const AboutPage())),
   _more(Icons.ondemand_video,'ویدئوهای آموزشی',()=>push(const TutorialsPage())),
   _more(Icons.music_note,'موسیقی چایسا',()=>push(const MusicPage())),
  ]),secondChild:const SizedBox.shrink()),
  const SizedBox(height:12),
  Align(alignment:Alignment.center,child:IconButton(tooltip:'موسیقی چایسا',onPressed:()=>push(const MusicPage()),icon:const Icon(Icons.music_note,color:gold,size:22))),
  const SizedBox(height:8),
  OutlinedButton.icon(onPressed:()=>SystemNavigator.pop(),icon:const Icon(Icons.exit_to_app),label:const Text('خروج از فروشگاه')),
  const SizedBox(height:18),
  const Center(child:Text('CHAYSA | چایسا',style:TextStyle(color:forest,fontWeight:FontWeight.bold)))
 ]);
 Widget _calendarFace()=>Container(width:116,height:116,decoration:BoxDecoration(shape:BoxShape.circle,color:forest,border:Border.all(color:gold,width:2),boxShadow:[BoxShadow(color:forest.withOpacity(.12),blurRadius:8)]),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Text('تقویم',style:TextStyle(color:Color(0xFFF0D58C),fontSize:11)),Text(jalaliDate(now),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:13)),const SizedBox(height:3),Text(fa('${now.year}/${now.month.toString().padLeft(2,'0')}/${now.day.toString().padLeft(2,'0')}'),style:const TextStyle(color:Colors.white70,fontSize:10))]));
 Widget _analogClock()=>SizedBox(width:116,height:116,child:CustomPaint(painter:ClockFacePainter(now)));
 Widget _more(IconData i,String t,VoidCallback f)=>Card(color:Colors.white,child:ListTile(leading:Icon(i,color:gold),title:Text(t),trailing:const Icon(Icons.chevron_left),onTap:f));
 Widget title(String t,VoidCallback f)=>Row(children:[Expanded(child:Text(t,style:const TextStyle(color:forest,fontSize:17,fontWeight:FontWeight.w900))),TextButton(onPressed:f,child:const Text('مشاهده همه'))]);
 Widget chip(String t,String emoji,Color color,VoidCallback f)=>Expanded(child:InkWell(onTap:f,borderRadius:BorderRadius.circular(15),child:Container(height:88,decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(15)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(emoji,style:const TextStyle(fontSize:25)),Text(t,style:const TextStyle(color:forest,fontWeight:FontWeight.bold))]))));
 Widget home()=>ListView(padding:const EdgeInsets.all(15),children:[Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:forest,border:Border.all(color:gold),borderRadius:BorderRadius.circular(22)),child:Column(children:[Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[_clock('تقویم چایسا','${jalaliDate(now)}'),_clock('ساعت محلی',fa('${now.hour.toString().padLeft(2,'0')}:${now.minute.toString().padLeft(2,'0')}:${now.second.toString().padLeft(2,'0')}'))]),const SizedBox(height:14),Image.asset('assets/chaysa_logo.png',height:88),const Text('چایسا',style:TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.bold)),const Text('فروشگاهی برای انتخاب‌های تازه',style:TextStyle(color:Color(0xFFEDE2C7)))])),const SizedBox(height:12),Card(color:Colors.white,child:const ListTile(leading:Icon(Icons.waving_hand,color:gold),title:Text('سلام! خوش اومدی به چایسا 🌿',style:TextStyle(fontWeight:FontWeight.bold,color:forest)),subtitle:Text('خیلی خوشحالیم که اینجایی؛ امیدواریم لحظه‌های دل‌نشین و انتخاب‌های خوش‌طعم داشته باشی.'))),const SizedBox(height:12),Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFE5EADC),paper]),borderRadius:BorderRadius.circular(18)),child:const Text('از عطر چای و دمنوش تا طعم دل‌نشین ادویه',style:TextStyle(fontSize:18,color:forest,fontWeight:FontWeight.bold))),const SizedBox(height:18),title('دسته‌بندی محصولات',()=>setState(()=>tab=1)),Row(children:[chip('چای','🍵',const Color(0xFFE7EBDD),()=>setState((){category='چای';tab=1;})),const SizedBox(width:8),chip('دمنوش','🌿',const Color(0xFFF2E5D5),()=>setState((){category='دمنوش';tab=1;})),const SizedBox(width:8),chip('ادویه','🫙',const Color(0xFFF1E5C9),()=>setState((){category='ادویه';tab=1;}))]),const SizedBox(height:18),title('پیشنهادهای چایسا',()=>setState(()=>tab=1)),...products.take(4).map(card),const SizedBox(height:12),Card(child:ListTile(leading:const Icon(Icons.music_note,color:gold),title:const Text('موسیقی چایسا'),subtitle:Text('آهنگ ${fa('${track+1}')} از ۴'),trailing:const Icon(Icons.play_arrow),onTap:()=>push(MusicPage(initial:track)))),const SizedBox(height:12),const Text('از دوستان خود برای چشیدن طعم زندگی دعوت کنید',style:TextStyle(fontWeight:FontWeight.bold,color:forest,fontSize:16)),const Text('یک دعوت دوستانه برای تجربه طعم‌های تازه در چایسا'),FilledButton(onPressed:()=>push(const InvitePage()),child:const Text('ارسال دعوت‌نامه')),const SizedBox(height:12),title('درباره چایسا',()=>push(const AboutPage())),const Text('چایسا، فروشگاهی برای انتخاب‌های متنوع امروز و فردا؛ با نگاهی به فرصت‌های تازه در آینده.',style:TextStyle(height:1.9)),OutlinedButton(onPressed:()=>push(const QuestionPage()),child:const Text('پرسش از شما، پاسخ از ما')),const Center(child:Text('CHAYSA | چایسا',style:TextStyle(color:forest,fontWeight:FontWeight.bold)))]);
 Widget _clock(String t,String v)=>Column(children:[Text(t,style:const TextStyle(color:Color(0xFFF0D58C),fontSize:10)),Text(v,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold))]);
 Widget card(Product p)=>Padding(padding:const EdgeInsets.only(bottom:8),child:Card(color:Colors.white,elevation:0,child:ListTile(onTap:()=>push(ProductPage(p)),leading:CircleAvatar(backgroundColor:const Color(0xFFE5EADC),child:Text(p.category=='چای'?'🍵':p.category=='دمنوش'?'🌿':'🫙')),title:Text(p.name,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text('شناسه کالا: ${p.code}',style:const TextStyle(fontSize:11)),trailing:Text(p.priceText,style:const TextStyle(color:forest,fontWeight:FontWeight.bold)))));
 Widget filters()=>SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:['همه','چای','دمنوش','ادویه'].map((v)=>Padding(padding:const EdgeInsets.only(left:6),child:ChoiceChip(label:Text(v),selected:category==v,onSelected:(_)=>setState(()=>category=v)))).toList()));
 Widget productList()=>Column(children:[Padding(padding:const EdgeInsets.all(15),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('محصولات چایسا',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold,color:forest)),const Text('انتخابی تازه برای هر سلیقه'),const SizedBox(height:10),filters(),Text('${fa('${visible.length}')} محصول · ${synced?'همگام با فروشگاه':'فهرست ذخیره‌شده'}',style:const TextStyle(fontSize:11,color:muted))])),Expanded(child:ListView(padding:const EdgeInsets.symmetric(horizontal:15),children:visible.map(card).toList()))]);
 Widget searchPage()=>Column(children:[Padding(padding:const EdgeInsets.all(15),child:Column(children:[const Text('جست‌وجو در چایسا',style:TextStyle(fontSize:22,color:forest,fontWeight:FontWeight.bold)),TextField(onChanged:(v)=>setState(()=>query=v),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'نام محصول یا شناسه کالا')),const SizedBox(height:8),filters()])),Expanded(child:ListView(padding:const EdgeInsets.symmetric(horizontal:15),children:visible.isEmpty?[const Text('نتیجه‌ای پیدا نشد.')]:visible.map(card).toList()))]);
 Widget more()=>ListView(padding:const EdgeInsets.all(15),children:[const Text('بیشتر درباره چایسا',style:TextStyle(fontSize:22,color:forest,fontWeight:FontWeight.bold)),_more(Icons.storefront,'درباره چایسا',()=>push(const AboutPage())),_more(Icons.question_answer,'پرسش از شما، پاسخ از ما',()=>push(const QuestionPage())),_more(Icons.card_giftcard,'دعوت دوستان',()=>push(const InvitePage())),_more(Icons.ondemand_video,'فیلم‌های آموزشی',()=>push(const TutorialsPage())),_more(Icons.music_note,'موسیقی چایسا',()=>push(const MusicPage())),_more(Icons.contact_support,'راه‌های ارتباطی',()=>push(const QuestionPage())),_more(Icons.exit_to_app,'خروج از فروشگاه',()=>push(const ExitPage()))]);
 Widget _more(IconData i,String t,VoidCallback f)=>Card(color:Colors.white,child:ListTile(leading:Icon(i,color:gold),title:Text(t),trailing:const Icon(Icons.chevron_left),onTap:f));
}

class ClockFacePainter extends CustomPainter{
 final DateTime time; ClockFacePainter(this.time);
 @override void paint(Canvas canvas,Size size){
  final c=Offset(size.width/2,size.height/2),r=size.width/2;
  final p=Paint()..color=forest; canvas.drawCircle(c,r,p);
  final ring=Paint()..color=gold..style=PaintingStyle.stroke..strokeWidth=2;canvas.drawCircle(c,r-2,ring);
  for(int i=0;i<60;i++){final a=i*math.pi/30-math.pi/2;final major=i%5==0;final inner=r-(major?13:8);final outer=r-5;final tick=Paint()..color=major?gold:Colors.white70..strokeWidth=major?2:1;canvas.drawLine(Offset(c.dx+inner*math.cos(a),c.dy+inner*math.sin(a)),Offset(c.dx+outer*math.cos(a),c.dy+outer*math.sin(a)),tick);}
  void hand(double angle,double length,double width,Color color){final a=angle-math.pi/2;final paint=Paint()..color=color..strokeWidth=width..strokeCap=StrokeCap.round;canvas.drawLine(c,Offset(c.dx+length*math.cos(a),c.dy+length*math.sin(a)),paint);}
  hand((time.hour%12+time.minute/60)*math.pi/6,r*.48,4,Colors.white);
  hand((time.minute+time.second/60)*math.pi/30,r*.68,2.5,gold);
  hand(time.second*math.pi/30,r*.76,1.2,Colors.white70);
  canvas.drawCircle(c,3,Paint()..color=gold);
 }
 @override bool shouldRepaint(covariant ClockFacePainter old)=>old.time!=time;
}
class ProductPage extends StatelessWidget{const ProductPage(this.p,{super.key});final Product p;@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('جزئیات محصول')),body:ListView(padding:const EdgeInsets.all(20),children:[Center(child:Text(p.category=='چای'?'🍵':p.category=='دمنوش'?'🌿':'🫙',style:const TextStyle(fontSize:80))),Text(p.name,style:const TextStyle(fontSize:23,color:forest,fontWeight:FontWeight.bold)),Text('دسته‌بندی: ${p.category}'),Text('شناسه کالا: ${p.code}'),Text(p.priceText,style:const TextStyle(fontSize:20,color:forest,fontWeight:FontWeight.bold)),const SizedBox(height:18),const Text('برای تکمیل سفارش، وارد بخش ثبت سفارش سایت چایسا می‌شوید. ثبت نهایی سفارش و ادامهٔ فرایند در سایت انجام می‌شود.',style:TextStyle(height:1.9)),const SizedBox(height:14),FilledButton.icon(onPressed:()=>openUrl(orderUrl),icon:const Icon(Icons.open_in_new),label:const Text('تکمیل سفارش در سایت چایسا'))])));}
class AboutPage extends StatelessWidget{const AboutPage({super.key});@override Widget build(BuildContext c)=>const InfoPage('درباره چایسا',['در حال حاضر فقط محصولات باکیفیت شرکت Taksoo در چایسا عرضه می‌شوند.']);}
class TutorialsPage extends StatelessWidget{const TutorialsPage({super.key});@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('ویدئوهای آموزشی چایسا')),body:ListView(padding:const EdgeInsets.all(22),children:[const Text('دیدن این آموزش‌ها به شما کمک می‌کند محصولات را بهتر بشناسید و با آگاهی بیشتر انتخاب و خرید کنید. همچنین اگر بیماری، شرایط جسمی خاص یا حساسیت دارید، پیش از مصرف محصول به مناسب‌بودن آن توجه کنید و در صورت نیاز با پزشک یا متخصص مشورت کنید.',style:TextStyle(fontSize:16,height:2)),const SizedBox(height:18),FilledButton.icon(onPressed:()=>openUrl('${site}tutorials.html'),icon:const Icon(Icons.open_in_new),label:const Text('مشاهده ویدئوهای آموزشی در سایت چایسا'))])));}
class InfoPage extends StatelessWidget{const InfoPage(this.title,this.lines,{super.key});final String title;final List<String> lines;@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:Text(title)),body:ListView(padding:const EdgeInsets.all(22),children:lines.map((s)=>Padding(padding:const EdgeInsets.only(bottom:14),child:Text(s,style:const TextStyle(fontSize:16,height:2)))).toList())));}

class MusicPage extends StatefulWidget{const MusicPage({super.key,this.initial=0});final int initial;@override State<MusicPage> createState()=>_MusicPageState();}
class _MusicPageState extends State<MusicPage>{late int n;late WebViewController web;@override void initState(){super.initState();n=widget.initial;load();}void load(){web=WebViewController()..setJavaScriptMode(JavaScriptMode.unrestricted)..loadRequest(Uri.parse('https://suno.com/embed/${tracks[n]}?autoplay=1'));}void select(int v)=>setState((){n=(v+4)%4;load();});@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('موسیقی چایسا')),body:ListView(padding:const EdgeInsets.all(15),children:[const Text('چهار قطعهٔ موسیقی چایسا',style:TextStyle(fontSize:18,color:forest,fontWeight:FontWeight.bold)),Container(height:180,margin:const EdgeInsets.symmetric(vertical:14),clipBehavior:Clip.antiAlias,decoration:BoxDecoration(borderRadius:BorderRadius.circular(12)),child:WebViewWidget(controller:web)),Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[IconButton(onPressed:()=>select(n-1),icon:const Icon(Icons.skip_previous)),Text('آهنگ ${fa('${n+1}')} از ۴'),IconButton(onPressed:()=>select(n+1),icon:const Icon(Icons.skip_next))]),...List.generate(4,(i)=>ListTile(title:Text('آهنگ ${fa('${i+1}')}'),leading:const Icon(Icons.music_note,color:gold),selected:i==n,onTap:()=>select(i)))])));}

class QuestionPage extends StatefulWidget{const QuestionPage({super.key});@override State<QuestionPage> createState()=>_QuestionState();}
class _QuestionState extends State<QuestionPage>{final q=TextEditingController(),contact=TextEditingController();String? method;String status='';bool busy=false;@override void dispose(){q.dispose();contact.dispose();super.dispose();}Future<void> send()async{if(q.text.trim().isEmpty||contact.text.trim().isEmpty||method==null){setState(()=>status='لطفاً متن سؤال و راه دریافت پاسخ را کامل کن.');return;}setState((){busy=true;status='در حال ارسال...';});try{final h=HttpClient();final r=await h.postUrl(Uri.parse(questionApi));r.headers.contentType=ContentType.json;r.write(jsonEncode({'message':'درخواست جدید از اپلیکیشن چایسا\n\nمتن سؤال یا درخواست:\n${q.text.trim()}\n\nروش دریافت پاسخ: ${method!}\nشماره یا شناسه: ${contact.text.trim()}'}));final res=await r.close();final body=jsonDecode(await res.transform(utf8.decoder).join());h.close();if(res.statusCode<200||res.statusCode>=300||body['ok']!=true)throw Exception();setState((){status='درخواستت با موفقیت ثبت شد. همکاران چایسا پاسخ رو از راه انتخابی‌ات ارسال می‌کنن.';q.clear();contact.clear();});}catch(_){setState(()=>status='ارسال ناموفق بود؛ اتصال اینترنت را بررسی کن و دوباره تلاش کن.');}finally{if(mounted)setState(()=>busy=false);}}@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('پرسش از شما، پاسخ از ما')),body:ListView(padding:const EdgeInsets.all(18),children:[const Text('سؤال، ابهام یا پیشنهادت رو برامون بنویس. همکاران چایسا بررسی می‌کنن و از راه ارتباطی انتخابی‌ات پاسخ می‌دن.',style:TextStyle(height:1.9)),const SizedBox(height:15),TextField(controller:q,maxLength:2000,maxLines:4,decoration:const InputDecoration(labelText:'متن سؤال یا درخواست')),const SizedBox(height:12),const Text('روش دریافت پاسخ'),Wrap(spacing:6,children:['تلگرام','روبیکا','بله','اینستاگرام'].map((m)=>ChoiceChip(label:Text(m),selected:method==m,onSelected:(_)=>setState(()=>method=m))).toList()),const SizedBox(height:12),TextField(controller:contact,decoration:InputDecoration(labelText:method==null?'شماره تلفن یا شناسه انتخاب‌شده':'شناسه $method')),const SizedBox(height:10),const Text('اطلاعات شما نزد چایسا محفوظ می‌مونه و فقط برای پاسخ‌گویی به همین درخواست استفاده می‌شه.',style:TextStyle(fontSize:12,color:muted,height:1.8)),const SizedBox(height:12),FilledButton(onPressed:busy?null:send,child:Text(busy?'در حال ارسال...':'ارسال درخواست')),if(status.isNotEmpty)Text(status,textAlign:TextAlign.center,style:const TextStyle(height:1.8))])));}

const inviteText={'luxury':'با سلیقه‌ای از جنس آرامش، به دنیای عطرها و طعم‌های منتخب چایسا دعوتی. امیدواریم این همراهی برایت دل‌نشین و به‌یادماندنی باشد.','friendly':'گفتیم یک گوشه دنج از دنیای چایسا را با تو قسمت کنیم. بیا تا از عطر چای و طعم لحظه‌های خوب، کنار هم لذت ببریم.','art':'گاهی یک عطر، پنجره‌ای به خاطره‌ای دور است؛ و گاهی یک فنجان، آغاز یک روایت تازه. به روایت چایسا خوش آمدی.','religious':'امیدواریم روزگارت سرشار از آرامش، تندرستی و برکت باشد. خوشحالیم که می‌توانیم گوشه‌ای از لحظه‌های خوبت را با چایسا همراه شویم.','mystic':'در میان شتاب روزگار، گاهی یک مکث کوتاه کافی‌ست؛ یک عطر، یک فنجان، و بازگشت به روشنایی درون. به خلوت دل‌نشین چایسا دعوتی.','humor':'ورود به چایسا ممکن است باعث لبخند، انتخاب‌های خوشمزه و دلتنگی برای یک فنجان دیگر شود! مسئولیت این اتفاقات با خودت؛ ما فقط دعوتت کردیم.'};
const inviteLabels={'luxury':'لوکس و رسمی','friendly':'صمیمی و دوستانه','art':'هنری و شاعرانه','religious':'مذهبی و معنوی','mystic':'عارفانه و تأمل‌برانگیز','humor':'طنز و شوخ‌طبعانه'};
class InvitePage extends StatefulWidget{const InvitePage({super.key});@override State<InvitePage> createState()=>_InviteState();}
class _InviteState extends State<InvitePage>{final name=TextEditingController(),family=TextEditingController(),title=TextEditingController();String style='luxury',link='',message='';@override void dispose(){name.dispose();family.dispose();title.dispose();super.dispose();}void make(){if(name.text.trim().isEmpty)return;final params={'name':name.text.trim(),'style':style};if(family.text.trim().isNotEmpty)params['surname']=family.text.trim();if(title.text.trim().isNotEmpty)params['title']=title.text.trim();link=Uri.parse('${site}invitation.html').replace(queryParameters:params).toString();final full=[name.text.trim(),family.text.trim()].where((x)=>x.isNotEmpty).join(' ');final greeting=title.text.trim().isEmpty?full:'$full، ${title.text.trim()}';message='سلام $greeting 🌿\n\n${inviteText[style]}\n\nخوشحال می‌شویم مهمان دنیای چایسا باشی:\n$link\n\nبا مهر، چایسا';setState((){});}@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('ساخت دعوت‌نامه اختصاصی')),body:ListView(padding:const EdgeInsets.all(18),children:[const Text('برای هر دوست، یک دعوت با نام و حال‌وهوای دلخواهت بساز. بدون نیاز به ربات یا تنظیمات اضافی.',style:TextStyle(height:1.9)),TextField(controller:name,decoration:const InputDecoration(labelText:'نام مخاطب *')),TextField(controller:family,decoration:const InputDecoration(labelText:'نام خانوادگی (اختیاری)')),TextField(controller:title,decoration:const InputDecoration(labelText:'خطاب دلخواه (اختیاری)')),const SizedBox(height:12),DropdownButtonFormField(value:style,items:inviteLabels.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value))).toList(),onChanged:(v)=>setState(()=>style=v??'luxury')),const SizedBox(height:12),FilledButton(onPressed:make,child:const Text('ساخت دعوت‌نامه')),if(link.isNotEmpty)...[const Text('لینک اختصاصی مخاطب'),SelectableText(link),OutlinedButton(onPressed:()=>Clipboard.setData(ClipboardData(text:link)),child:const Text('کپی لینک')),const Text('متن آماده برای ارسال'),SelectableText(message),FilledButton(onPressed:()=>Clipboard.setData(ClipboardData(text:message)),child:const Text('کپی متن کامل دعوت‌نامه')),OutlinedButton(onPressed:()=>openUrl('https://t.me/share/url?url=${Uri.encodeComponent(link)}&text=${Uri.encodeComponent(message)}'),child:const Text('ارسال از طریق تلگرام')),const Text('اطلاعات حساس را در لینک دعوت‌نامه وارد نکن.',style:TextStyle(fontSize:11,color:muted))]])));}

class ExitPage extends StatelessWidget{const ExitPage({super.key});@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(backgroundColor:forest,body:Center(child:Container(margin:const EdgeInsets.all(22),padding:const EdgeInsets.all(28),decoration:BoxDecoration(border:Border.all(color:gold),borderRadius:BorderRadius.circular(25)),child:Column(mainAxisSize:MainAxisSize.min,children:[Image.asset('assets/chaysa_logo.png',height:70),const SizedBox(height:20),const Text('فعلاً خداحافظ 😢',style:TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.bold)),const Text('... ولی قول بده زود برگردی 🙏',style:TextStyle(color:Color(0xFFF0D99E),fontSize:19)),const SizedBox(height:20),OutlinedButton(onPressed:()=>SystemNavigator.pop(),style:OutlinedButton.styleFrom(foregroundColor:gold,side:const BorderSide(color:gold)),child:const Text('خدا نگهدارت باشه'))])))));}
