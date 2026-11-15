import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'chaysa_3d_mascot.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main()=>runApp(const ChaysaApp());
const burgundy=Color(0xFF48213B), coral=Color(0xFFE85D75), blush=Color(0xFFF4A6A8), lavender=Color(0xFFB9A0D8), ivory=Color(0xFFFFF0E8), muted=Color(0xFF777777);
const forest=burgundy, green=coral, gold=lavender, paper=ivory, ink=burgundy;
const site='https://chaysa.up.railway.app/';
const orderUrl='${site}products.html#products';
const questionApi='https://black-mud-3a10.faryadereza.workers.dev/';
const tracks=['c5f7a061-299b-4b1d-a8f4-06743f2aa292','bd6ae157-548b-4b59-a459-7a4b30d97352','69996b36-0658-42e4-8955-d05a9247e799','54319a6b-bb2b-4d49-a1bc-6e04ef23f887'];

final mainShellKey=GlobalKey<_MainShellState>();
class ChaysaApp extends StatelessWidget { const ChaysaApp({super.key}); @override Widget build(BuildContext c)=>MaterialApp(title:'چایسا',debugShowCheckedModeBanner:false,theme:ThemeData(useMaterial3:true,scaffoldBackgroundColor:ivory,colorScheme:ColorScheme.fromSeed(seedColor:burgundy,primary:burgundy,secondary:coral,tertiary:lavender,surface:ivory),appBarTheme:const AppBarTheme(backgroundColor:burgundy,foregroundColor:Colors.white),filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(backgroundColor:coral,foregroundColor:Colors.white)),inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.all(Radius.circular(13))))),builder:(context,child)=>Overlay(initialEntries:[OverlayEntry(builder:(context)=>Listener(onPointerDown:(_)=>mainShellKey.currentState?.react(),child:Column(children:[Expanded(child:Stack(children:[Positioned.fill(child:child??const SizedBox.shrink()),if(!Platform.environment.containsKey('FLUTTER_TEST')) const Positioned(right:2,bottom:0,child:Chaysa3DMascot(width:108,height:132)),Positioned(left:8,top:8,child:SafeArea(child:GlobalMusicControl())),Positioned(right:8,top:8,child:SafeArea(child:IconButton.filledTonal(tooltip:'خروج',onPressed:()=>mainShellKey.currentState?.openExit(),icon:const Icon(Icons.logout),style:IconButton.styleFrom(backgroundColor:Colors.white,foregroundColor:burgundy))))])),CompactBottomBar(selected:mainShellKey.currentState?.tab??0,onSelect:(v)=>mainShellKey.currentState?.goTab(v))])))]),home:MainShell(key:mainShellKey)); }
class CompactBottomBar extends StatelessWidget { const CompactBottomBar({super.key,required this.selected,required this.onSelect}); final int selected; final ValueChanged<int> onSelect; @override Widget build(BuildContext c)=>Material(color:Colors.white,elevation:8,child:SafeArea(top:false,child:Container(height:48,decoration:const BoxDecoration(border:Border(top:BorderSide(color:Color(0xFFF4A6A8)))),child:Row(children:[_item(0,Icons.home_outlined,'خانه'),_item(1,Icons.shopping_bag_outlined,'محصولات')])))); Widget _item(int i,IconData icon,String label)=>Expanded(child:InkWell(onTap:()=>onSelect(i),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon,size:19,color:selected==i?forest:muted),Text(label,style:TextStyle(fontSize:10,color:selected==i?forest:muted,fontWeight:selected==i?FontWeight.bold:FontWeight.normal))]))); }


class GlobalMusicControl extends StatefulWidget {
  const GlobalMusicControl({super.key});
  @override
  State<GlobalMusicControl> createState() => _GlobalMusicControlState();
}

class _GlobalMusicControlState extends State<GlobalMusicControl> {
  WebViewController? _controller;
  bool _playing = false;
  bool _lastChoice = false;

  @override
  void initState() {
    super.initState();
    _restoreChoice();
  }

  Future<void> _restoreChoice() async {
    if (Platform.environment.containsKey('FLUTTER_TEST')) return;
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _lastChoice = prefs.getBool('chaysa_music_last_enabled') ?? false);
  }

  Future<void> _toggle() async {
    if (_playing) {
      setState(() {
        _controller = null;
        _playing = false;
        _lastChoice = false;
      });
    } else {
      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Colors.transparent);
      try {
        await controller.loadRequest(
          Uri.parse('https://suno.com/embed/${tracks[0]}?autoplay=1'),
        );
      } catch (_) {
        return;
      }
      if (!mounted) return;
      setState(() {
        _controller = controller;
        _playing = true;
        _lastChoice = true;
      });
    }
    if (!Platform.environment.containsKey('FLUTTER_TEST')) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('chaysa_music_last_enabled', _lastChoice);
    }
  }

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton.filledTonal(
            tooltip: _playing
                ? 'توقف موسیقی'
                : (_lastChoice ? 'پخش دوباره موسیقی' : 'پخش موسیقی'),
            onPressed: _toggle,
            icon: Icon(_playing ? Icons.music_off : Icons.music_note_outlined),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: burgundy,
            ),
          ),
          if (_controller != null)
            Positioned(
              left: -2,
              top: -2,
              width: 1,
              height: 1,
              child: Opacity(
                opacity: 0,
                child: IgnorePointer(
                  child: WebViewWidget(controller: _controller!),
                ),
              ),
            ),
        ],
      );
}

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
 int tab=0,track=0,homeMenu=0; String category='همه',query=''; List<Product> products=fallbackCatalog(); final Map<String,int> cart={}; bool synced=false,showMore=false; DateTime now=DateTime.now(); late Timer timer; String customerName='',mascotLine=''; bool mascotForward=false;
 @override void initState(){super.initState();timer=Timer.periodic(const Duration(seconds:1),(_){if(mounted)setState(()=>now=DateTime.now());});_loadCustomerIdentity();sync();}
 @override void dispose(){timer.cancel();super.dispose();}
 void react([String? line]){if(!mounted)return;chaysaMascotSignal.value++;if(line!=null)setState(()=>mascotLine=line);}
 Future<void> _loadCustomerIdentity()async{if(Platform.environment.containsKey('FLUTTER_TEST'))return;final prefs=await SharedPreferences.getInstance();final saved=prefs.getString('chaysa_customer_name');if(saved!=null&&saved.trim().isNotEmpty){if(mounted)setState(()=>customerName=saved.trim());return;}if(prefs.getBool('chaysa_name_prompt_skipped')==true)return;WidgetsBinding.instance.addPostFrameCallback((_)async{await Future.delayed(const Duration(milliseconds:500));if(!mounted)return;final controller=TextEditingController();final value=await showDialog<String>(context:context,barrierDismissible:false,builder:(ctx)=>Directionality(textDirection:TextDirection.rtl,child:AlertDialog(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24)),content:Column(mainAxisSize:MainAxisSize.min,children:[const Chaysa3DMascot(width:100,height:118),const SizedBox(height:8),const Text('سلام! خیلی خوش اومدی به چایسا ☕',textAlign:TextAlign.center,style:TextStyle(fontWeight:FontWeight.bold,color:forest,fontSize:17)),const SizedBox(height:8),const Text('میشه اسمت رو اینجا بنویسی تا از این به بعد با اسم خودت صدات کنم؟ قول می‌دم فقط برای صمیمی‌تر شدن گفت‌وگومونه!',textAlign:TextAlign.center,style:TextStyle(height:1.8)),const SizedBox(height:14),TextField(controller:controller,autofocus:true,textCapitalization:TextCapitalization.words,decoration:const InputDecoration(hintText:'اسم شما',prefixIcon:Icon(Icons.person_outline))),]),actionsAlignment:MainAxisAlignment.spaceBetween,actions:[TextButton(onPressed:()=>Navigator.pop(ctx,''),child:const Text('× رد کردن')),FilledButton(onPressed:()=>Navigator.pop(ctx,controller.text.trim()),child:const Text('ثبت اسم'))])));controller.dispose();if(!mounted)return;if(value!=null&&value.trim().isNotEmpty){await prefs.setString('chaysa_customer_name',value.trim());setState(()=>customerName=value.trim());react('${value.trim()} جان، خوش اومدی! بفرما چایی ☕');}else{await prefs.setBool('chaysa_name_prompt_skipped',true);}});}
 Future<void> sync()async{final h=HttpClient()..connectionTimeout=const Duration(seconds:8);try{final req=await h.getUrl(Uri.parse('${site}products.html'));final res=await req.close().timeout(const Duration(seconds:12));if(res.statusCode!=200)return;final html=await res.transform(utf8.decoder).join();final found=<Product>[];for(final c in RegExp(r'<details class="card category-card">([\s\S]*?)</details>').allMatches(html)){final b=c.group(1)!;final cat=RegExp(r'<h3>(.*?)</h3>').firstMatch(b)?.group(1)??'';for(final m in RegExp(r'<div class="product-row">\s*<img[^>]*>\s*<div class="product-info">\s*<strong>(.*?)</strong>\s*<small>شناسه کالا:\s*(.*?)</small>\s*</div>\s*<b class="product-price">([^<]+)</b>\s*</div>').allMatches(b)){final price=int.tryParse(m.group(3)!.replaceAll(RegExp(r'[^0-9]'),''))??0;if(price>0)found.add(Product(cat,m.group(1)!,m.group(2)!,price));}}if(found.isNotEmpty&&mounted)setState((){products=found;synced=true;});}catch(_){}finally{h.close(force:true);}}
 List<Product> get visible=>products.where((p)=>(category=='همه'||p.category==category)&&(query.isEmpty||p.name.contains(query)||p.code.contains(query)||p.category.contains(query))).toList();
 void addToCart(Product p,int quantity){setState(()=>cart[p.code]=((cart[p.code]??0)+quantity).clamp(1,999).toInt());}
 int get cartCount=>cart.values.fold(0,(a,b)=>a+b);
 int get cartTotal{var total=0;for(final entry in cart.entries){for(final product in products){if(product.code==entry.key){total+=product.price*entry.value;break;}}}return total;}
 Future<void> checkout(){if(cart.isEmpty)return Future.value();final payload=cart.entries.map((e)=>'${e.key.replaceAll(RegExp(r'[^0-9]'), '')}:${e.value}').where((e)=>e.startsWith(RegExp(r'\\d'))).join(',');if(payload.isEmpty)return Future.value();final query=Uri(queryParameters:{'app_cart':payload}).query;return openUrl('${site}products.html?$query#products');}
 void push(Widget p)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>p));
 void openExit()=>push(const ExitPage());
 void goTab(int v){if(!mounted)return;setState(()=>tab=v);Navigator.of(context).popUntil((route)=>route.isFirst);}
 @override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(body:IndexedStack(index:tab,children:[home(),productList()]))); 
 Widget home()=>ListView(padding:const EdgeInsets.fromLTRB(14,22,14,18),children:[
  Row(mainAxisAlignment:MainAxisAlignment.center,children:[_calendarFace(),const SizedBox(width:12),_analogClock()]),
  const SizedBox(height:14),
  Center(child:Image.asset('assets/chaysa_logo.png',height:86,fit:BoxFit.contain)),
  const SizedBox(height:8),
  Container(padding:const EdgeInsets.symmetric(horizontal:16,vertical:12),decoration:BoxDecoration(border:Border.all(color:gold.withOpacity(.75)),borderRadius:BorderRadius.circular(16),color:ivory),child:const Text('از عطر چای و دمنوش تا طعم دل‌نشین ادویه؛ چایسا فروشگاهی برای طعم‌های تازه و انتخابی آگاهانه است.',textAlign:TextAlign.center,style:TextStyle(fontSize:14,height:1.9,color:forest,fontWeight:FontWeight.w600))),
  const SizedBox(height:14),
  Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:5),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18),border:Border.all(color:gold.withOpacity(.65)),boxShadow:[BoxShadow(color:burgundy.withOpacity(.05),blurRadius:12,offset:const Offset(0,3))]),child:TextField(textDirection:TextDirection.rtl,onChanged:(v)=>setState(()=>query=v),onSubmitted:(_)=>setState(()=>tab=1),decoration:InputDecoration(hintText:'دنبال چه طعمی می‌گردی؟',prefixIcon:const Icon(Icons.search,color:coral),border:InputBorder.none,contentPadding:const EdgeInsets.symmetric(vertical:12,horizontal:8)))),
  const SizedBox(height:18),
  Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
   SizedBox(width:76,child:Column(children:[
    _menuEntry(0,Icons.home_outlined,'خانه'),
    _menuEntry(1,Icons.shopping_bag_outlined,'محصولات'),
    _menuEntry(2,Icons.widgets_outlined,'امکانات'),
   ])),
   const SizedBox(width:10),
   Expanded(child:_homeCenter()),
  ]),
  const SizedBox(height:18),
  const Center(child:Text('CHAYSA',style:TextStyle(color:forest,fontWeight:FontWeight.bold,letterSpacing:2)))
 ]);
 Widget _menuEntry(int index,IconData icon,String label)=>Padding(padding:const EdgeInsets.only(bottom:8),child:Material(color:homeMenu==index?coral.withOpacity(.13):Colors.white,borderRadius:BorderRadius.circular(13),child:InkWell(borderRadius:BorderRadius.circular(13),onTap:(){if(index==1){setState(()=>tab=1);return;}if(index==0){setState(()=>homeMenu=0);return;}if(index==3){push(const QuestionPage());return;}if(index==4){push(const InvitePage());return;}if(index==5){push(const AboutPage());return;}setState(()=>homeMenu=index);},child:Container(padding:const EdgeInsets.symmetric(vertical:9,horizontal:3),decoration:BoxDecoration(borderRadius:BorderRadius.circular(13),border:Border.all(color:homeMenu==index?coral.withOpacity(.5):gold.withOpacity(.22))),child:Column(children:[Icon(icon,size:19,color:homeMenu==index?coral:forest),const SizedBox(height:4),Text(label,textAlign:TextAlign.center,style:TextStyle(fontSize:9,color:forest,fontWeight:homeMenu==index?FontWeight.bold:FontWeight.normal))])))));
 Widget _homeCenter(){
  if(homeMenu==2)return Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16),border:Border.all(color:gold.withOpacity(.4))),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[const Text('امکانات بیشتر',textAlign:TextAlign.center,style:TextStyle(color:forest,fontWeight:FontWeight.bold,fontSize:16)),const SizedBox(height:8),_more(Icons.card_giftcard,'کارت پستال و دعوت‌نامه',()=>push(const InvitePage())),_more(Icons.question_answer,'پرسش و پاسخ',()=>push(const QuestionPage())),_more(Icons.storefront,'درباره ما',()=>push(const AboutPage())),_more(Icons.ondemand_video,'ویدئوهای آموزشی',()=>push(const TutorialsPage()))]));
  return Container(padding:const EdgeInsets.all(15),constraints:const BoxConstraints(minHeight:210),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18),border:Border.all(color:gold.withOpacity(.45)),boxShadow:[BoxShadow(color:burgundy.withOpacity(.04),blurRadius:12,offset:const Offset(0,3))]),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
   if(homeMenu==0)...[const Text('به دنیای چایسا خوش اومدی!',textAlign:TextAlign.center,style:TextStyle(fontSize:17,color:forest,fontWeight:FontWeight.bold)),const SizedBox(height:9),const Text('اینجا می‌تونی طعم تازهٔ لحظه‌هات رو پیدا کنی.',textAlign:TextAlign.center,style:TextStyle(height:1.9,color:muted)),const SizedBox(height:14),FilledButton.icon(onPressed:(){setState(()=>tab=1);react('بریم سراغ طعم‌های تازه؟');},icon:const Icon(Icons.arrow_back),label:const Text('دیدن محصولات'))]
   else ...[const Text('محصولات چایسا',style:TextStyle(fontSize:17,color:forest,fontWeight:FontWeight.bold)),const SizedBox(height:8),const Text('برای دیدن و انتخاب محصولات، اینجا رو لمس کن.',textAlign:TextAlign.center,style:TextStyle(height:1.8,color:muted)),const SizedBox(height:12),FilledButton(onPressed:()=>setState(()=>tab=1),child:const Text('رفتن به محصولات'))]
  ]));
 }
 Widget _calendarFace()=>Container(width:116,height:116,decoration:BoxDecoration(shape:BoxShape.circle,color:forest,border:Border.all(color:gold,width:2),boxShadow:[BoxShadow(color:forest.withOpacity(.12),blurRadius:8)]),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Text('تقویم',style:TextStyle(color:Color(0xFFF4A6A8),fontSize:11)),Text(jalaliDate(now),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:13)),const SizedBox(height:3),Text(fa('${now.year}/${now.month.toString().padLeft(2,'0')}/${now.day.toString().padLeft(2,'0')}'),style:const TextStyle(color:Colors.white70,fontSize:10))]));
 Widget _analogClock()=>SizedBox(width:116,height:116,child:CustomPaint(painter:ClockFacePainter(now)));
 Widget _more(IconData i,String t,VoidCallback f)=>Card(color:Colors.white,child:ListTile(leading:Icon(i,color:gold),title:Text(t),trailing:const Icon(Icons.chevron_left),onTap:(){final line=t=='دعوت دوستان'?'دوستات رو هم به چایسا دعوت می‌کنی؟':t=='پرسش و پاسخ'?'سؤالی داری؟ من گوش می‌دم!':t=='ویدئوهای آموزشی'?'بیا با هم بیشتر یاد بگیریم!':t=='موسیقی چایسا'?'یه موسیقی دل‌نشین گوش کنیم؟':'بیا بیشتر با چایسا آشنا شو!';react(line);f();}));
 Widget card(Product p)=>Padding(padding:const EdgeInsets.only(bottom:8),child:Card(color:Colors.white,elevation:0,child:ListTile(onTap:(){react('دوست داری دربارهٔ ${p.name} بیشتر بدونی؟');push(ProductPage(p,onAdd:(quantity){addToCart(p,quantity);Navigator.of(context).pop();}));},leading:CircleAvatar(backgroundColor:const Color(0xFFF4A6A8),child:Text(p.category=='چای'?'🍵':p.category=='دمنوش'?'🌿':'🫙')),title:Text(p.name,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text('شناسه کالا: ${p.code}',style:const TextStyle(fontSize:11)),trailing:Text(p.priceText,style:const TextStyle(color:forest,fontWeight:FontWeight.bold)))));
 Widget filters()=>SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:['همه','چای','دمنوش','ادویه'].map((v)=>Padding(padding:const EdgeInsets.only(left:6),child:ChoiceChip(label:Text(v),selected:category==v,onSelected:(_)=>setState(()=>category=v)))).toList()));
 Widget productList()=>Column(children:[Padding(padding:const EdgeInsets.all(15),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('محصولات چایسا',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold,color:forest)),const Text('انتخابی تازه برای هر سلیقه'),const SizedBox(height:10),filters(),Text('${fa('${visible.length}')} محصول · ${synced?'همگام با فروشگاه':'فهرست ذخیره‌شده'}',style:const TextStyle(fontSize:11,color:muted))])),Expanded(child:ListView(padding:const EdgeInsets.symmetric(horizontal:15),children:visible.map(card).toList())),if(cart.isNotEmpty)SafeArea(top:false,child:Container(margin:const EdgeInsets.fromLTRB(14,4,14,10),padding:const EdgeInsets.symmetric(horizontal:14,vertical:10),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16),border:Border.all(color:gold.withOpacity(.6))),child:Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[Text('${fa('$cartCount')} قلم در سبد',style:const TextStyle(color:forest,fontWeight:FontWeight.bold)),Text('${fa(cartTotal.toString())} تومان',style:const TextStyle(color:muted,fontSize:12))])),FilledButton.icon(onPressed:checkout,icon:const Icon(Icons.shopping_cart_checkout),label:const Text('ثبت سفارش'))])))]);
 Widget searchPage()=>Column(children:[Padding(padding:const EdgeInsets.all(15),child:Column(children:[const Text('جست‌وجو در چایسا',style:TextStyle(fontSize:22,color:forest,fontWeight:FontWeight.bold)),TextField(onChanged:(v)=>setState(()=>query=v),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'نام محصول یا شناسه کالا')),const SizedBox(height:8),filters()])),Expanded(child:ListView(padding:const EdgeInsets.symmetric(horizontal:15),children:visible.isEmpty?[const Text('نتیجه‌ای پیدا نشد.')]:visible.map(card).toList()))]);

}


class ChaysaCompanionCard extends StatelessWidget{
 const ChaysaCompanionCard({super.key,required this.name,required this.message,required this.forward});
 final String name,message; final bool forward;
 @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:10),decoration:BoxDecoration(color:const Color(0xFFFFF0E8),borderRadius:BorderRadius.circular(22),border:Border.all(color:gold.withOpacity(.55)),boxShadow:[BoxShadow(color:forest.withOpacity(.06),blurRadius:12,offset:const Offset(0,4))]),child:Row(children:[Expanded(child:AnimatedSwitcher(duration:const Duration(milliseconds:180),child:Text(message,key:ValueKey(message),textAlign:TextAlign.center,style:const TextStyle(color:forest,fontSize:13,height:1.9,fontWeight:FontWeight.w600)))),const SizedBox(width:8),AnimatedSlide(offset:forward?const Offset(-.16,-.04):Offset.zero,duration:const Duration(milliseconds:220),curve:Curves.easeOutBack,child:AnimatedScale(scale:forward?1.12:1,duration:const Duration(milliseconds:220),curve:Curves.easeOutBack,child:ChaysaMascot(size:92,surprised:forward)))]));
}
class ChaysaMascot extends StatelessWidget{
 const ChaysaMascot({super.key,this.size=100,this.surprised=false}); final double size; final bool surprised;
 @override Widget build(BuildContext context)=>SizedBox(width:size,height:size,child:CustomPaint(painter:ChaysaMascotPainter(surprised)));
}
class ChaysaMascotPainter extends CustomPainter{
 ChaysaMascotPainter(this.surprised); final bool surprised;
 @override void paint(Canvas canvas,Size size){
  final w=size.width,h=size.height,center=w*.49;
  final rect=Rect.fromLTWH(0,0,w,h);
  // Soft grounding shadow.
  final ground=Paint()..color=burgundy.withOpacity(.15)..maskFilter=const MaskFilter.blur(BlurStyle.normal,5);
  canvas.drawOval(Rect.fromCenter(center:Offset(center,h*.91),width:w*.62,height:h*.075),ground);

  // Limbs are layered behind the cup. A shaded stroke gives them a rounded look.
  final limb=Paint()
   ..shader=const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFFE8CFF2),Color(0xFFB9A0D8),Color(0xFF8F70B4)]).createShader(rect)
   ..style=PaintingStyle.stroke..strokeWidth=w*.068..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round;
  final leftHand=Offset(w*(surprised ? .105 : .045),h*(surprised ? .32 : .70));
  final rightHand=Offset(w*(surprised ? .91 : .955),h*(surprised ? .34 : .71));
  final armLeft=Path()..moveTo(w*.19,h*.54)..cubicTo(w*.10,h*.55,w*.035,h*.48,leftHand.dx,leftHand.dy);
  final armRight=Path()..moveTo(w*.70,h*.54)..cubicTo(w*.82,h*.56,w*.96,h*.48,rightHand.dx,rightHand.dy);
  canvas.drawPath(armLeft,limb);canvas.drawPath(armRight,limb);

  // Small palms with a highlight and two subtle finger marks.
  void drawHand(Offset p,bool left){
   final handRect=Rect.fromCenter(center:p,width:w*.105,height:w*.105);
   canvas.drawOval(handRect,Paint()..color=const Color(0xFFE8C9B7));
   canvas.drawOval(handRect.deflate(w*.012),Paint()..shader=const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFFFF0E8),Color(0xFFE8C9B7)]).createShader(handRect));
   final finger=Paint()..color=const Color(0xFFB98582)..strokeWidth=w*.009..strokeCap=StrokeCap.round;
   final sign=left?1.0:-1.0;
   canvas.drawLine(Offset(p.dx-sign*w*.012,p.dy-w*.012),Offset(p.dx-sign*w*.018,p.dy+w*.012),finger);
   canvas.drawLine(Offset(p.dx+sign*w*.010,p.dy-w*.008),Offset(p.dx+sign*w*.015,p.dy+w*.010),finger);
  }
  drawHand(leftHand,true);drawHand(rightHand,false);

  // Legs and little shoes have separate highlights to read as dimensional forms.
  final leg=Paint()..shader=const LinearGradient(colors:[Color(0xFFE8CFF2),Color(0xFF8F70B4)]).createShader(rect)..strokeWidth=w*.068..strokeCap=StrokeCap.round;
  canvas.drawLine(Offset(w*.34,h*.78),Offset(w*.32,h*.88),leg);
  canvas.drawLine(Offset(w*.57,h*.78),Offset(w*.59,h*.88),leg);
  void drawShoe(Offset p){
   final shoeRect=Rect.fromCenter(center:p,width:w*.19,height:h*.085);
   canvas.drawOval(shoeRect,Paint()..color=burgundy);
   canvas.drawOval(Rect.fromLTWH(shoeRect.left+w*.025,shoeRect.top+h*.012,shoeRect.width*.58,shoeRect.height*.28),Paint()..color=const Color(0xFFF4A6A8).withOpacity(.9));
  }
  drawShoe(Offset(w*.29,h*.89));drawShoe(Offset(w*.62,h*.89));

  // Handle behind the cup body.
  final handleRect=Rect.fromLTWH(w*.66,h*.35,w*.27,h*.37);
  final handle=Paint()..shader=const LinearGradient(colors:[Color(0xFFFFF0E8),Color(0xFFB9A0D8),Color(0xFFF4A6A8)]).createShader(handleRect)..style=PaintingStyle.stroke..strokeWidth=w*.09;
  canvas.drawOval(handleRect,handle);

  // Cup body: soft shadow, warm ceramic gradient and a fine rim highlight.
  final bodyRect=Rect.fromLTWH(w*.13,h*.28,w*.62,h*.53);
  final body=RRect.fromRectAndRadius(bodyRect,Radius.circular(w*.16));
  canvas.drawRRect(body,Paint()..color=burgundy.withOpacity(.12)..maskFilter=const MaskFilter.blur(BlurStyle.normal,3));
  final cup=Paint()..shader=const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFFFFFFF),Color(0xFFFFE0E2),Color(0xFFE4D7F3)]).createShader(bodyRect);
  canvas.drawRRect(body,cup);
  final shine=Paint()..shader=LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.white.withOpacity(.72),Colors.white.withOpacity(0)]).createShader(Rect.fromLTWH(w*.20,h*.31,w*.13,h*.40));
  canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*.20,h*.31,w*.13,h*.40),Radius.circular(w*.06)),shine);
  final rimRect=Rect.fromLTWH(w*.13,h*.25,w*.62,h*.12);
  canvas.drawOval(rimRect,Paint()..color=const Color(0xFFB9A0D8)..style=PaintingStyle.stroke..strokeWidth=w*.018);
  canvas.drawOval(Rect.fromLTWH(w*.18,h*.28,w*.52,h*.075),Paint()..shader=const LinearGradient(colors:[Color(0xFF6B4326),Color(0xFFB77A35)]).createShader(Rect.fromLTWH(w*.18,h*.28,w*.52,h*.08)));

  // Friendly face: open eyes, lifted brows, rosy cheeks and a clear smile.
  final eye=Paint()..color=burgundy;
  final eyeY=h*(surprised ? .49 : .52);
  for(final x in [w*.32,w*.55]){
   canvas.drawOval(Rect.fromCenter(center:Offset(x,eyeY),width:w*.055,height:h*.075),eye);
   canvas.drawCircle(Offset(x-w*.009,eyeY-h*.014),w*.014,Paint()..color=Colors.white);
  }
  final brow=Paint()..color=burgundy..strokeWidth=w*.018..strokeCap=StrokeCap.round;
  canvas.drawLine(Offset(w*.27,eyeY-h*.075),Offset(w*.37,eyeY-h*.09),brow);
  canvas.drawLine(Offset(w*.50,eyeY-h*.09),Offset(w*.60,eyeY-h*.075),brow);
  final cheek=Paint()..color=coral.withOpacity(.26);
  canvas.drawOval(Rect.fromCenter(center:Offset(w*.245,h*.61),width:w*.10,height:h*.055),cheek);
  canvas.drawOval(Rect.fromCenter(center:Offset(w*.625,h*.61),width:w*.10,height:h*.055),cheek);
  final smile=Paint()..color=const Color(0xFF8B4A36)..style=PaintingStyle.stroke..strokeWidth=w*.025..strokeCap=StrokeCap.round;
  if(surprised){
   canvas.drawOval(Rect.fromCenter(center:Offset(w*.44,h*.66),width:w*.07,height:h*.09),Paint()..color=const Color(0xFF8B4A36));
   canvas.drawOval(Rect.fromCenter(center:Offset(w*.44,h*.685),width:w*.035,height:h*.025),Paint()..color=coral);
  }else{
   canvas.drawArc(Rect.fromCenter(center:Offset(w*.44,h*.61),width:w*.18,height:h*.12),.15,math.pi-.3,false,smile);
  }

  // Steam and saucer finish the silhouette.
  final steam=Paint()..color=lavender.withOpacity(.85)..style=PaintingStyle.stroke..strokeWidth=w*.018..strokeCap=StrokeCap.round;
  for(int i=0;i<2;i++){
   final path=Path()..moveTo(w*(.36+i*.16),h*.22)..cubicTo(w*(.29+i*.16),h*.15,w*(.44+i*.16),h*.11,w*(.37+i*.16),h*.045);
   canvas.drawPath(path,steam);
  }
  canvas.drawOval(Rect.fromCenter(center:Offset(center,h*.83),width:w*.72,height:h*.075),Paint()..color=lavender.withOpacity(.8));
 }
 @override bool shouldRepaint(covariant ChaysaMascotPainter old)=>old.surprised!=surprised;
}

class ClockFacePainter extends CustomPainter{
 final DateTime time; ClockFacePainter(this.time);
 @override void paint(Canvas canvas,Size size){
  final c=Offset(size.width/2,size.height/2),r=size.width/2;
  final p=Paint()..color=forest; canvas.drawCircle(c,r,p);
  final ring=Paint()..color=gold..style=PaintingStyle.stroke..strokeWidth=2;canvas.drawCircle(c,r-2,ring);
  for(int i=0;i<60;i++){final a=i*math.pi/30-math.pi/2;final major=i%5==0;final inner=r-(major?13:8);final outer=r-5;final tick=Paint()..color=(major?gold:Colors.white70)..strokeWidth=major?2:1;canvas.drawLine(Offset(c.dx+inner*math.cos(a),c.dy+inner*math.sin(a)),Offset(c.dx+outer*math.cos(a),c.dy+outer*math.sin(a)),tick);}
  void hand(double angle,double length,double width,Color color){final a=angle-math.pi/2;final paint=Paint()..color=color..strokeWidth=width..strokeCap=StrokeCap.round;canvas.drawLine(c,Offset(c.dx+length*math.cos(a),c.dy+length*math.sin(a)),paint);}
  hand((time.hour%12+time.minute/60)*math.pi/6,r*.48,4,Colors.white);
  hand((time.minute+time.second/60)*math.pi/30,r*.68,2.5,gold);
  hand(time.second*math.pi/30,r*.76,1.2,Colors.white70);
  canvas.drawCircle(c,3,Paint()..color=gold);
 }
 @override bool shouldRepaint(covariant ClockFacePainter old)=>old.time!=time;
}
class ProductPage extends StatefulWidget{const ProductPage(this.p,{super.key,required this.onAdd});final Product p;final ValueChanged<int> onAdd;@override State<ProductPage> createState()=>_ProductPageState();}
class _ProductPageState extends State<ProductPage>{int quantity=1;@override Widget build(BuildContext c){final p=widget.p;return Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('جزئیات محصول')),body:ListView(padding:const EdgeInsets.all(20),children:[Center(child:Text(p.category=='چای'?'🍵':p.category=='دمنوش'?'🌿':'🫙',style:const TextStyle(fontSize:80))),Text(p.name,style:const TextStyle(fontSize:23,color:forest,fontWeight:FontWeight.bold)),Text('دسته‌بندی: ${p.category}'),Text('شناسه کالا: ${p.code}'),Text(p.priceText,style:const TextStyle(fontSize:20,color:forest,fontWeight:FontWeight.bold)),const SizedBox(height:20),const Text('تعداد موردنظر',style:TextStyle(fontWeight:FontWeight.bold,color:forest)),const SizedBox(height:8),Row(mainAxisAlignment:MainAxisAlignment.center,children:[IconButton(onPressed:quantity>1?()=>setState(()=>quantity--):null,icon:const Icon(Icons.remove_circle_outline)),Text(fa('$quantity'),style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),IconButton(onPressed:quantity<999?()=>setState(()=>quantity++):null,icon:const Icon(Icons.add_circle_outline))]),const SizedBox(height:14),FilledButton.icon(onPressed:()=>widget.onAdd(quantity),icon:const Icon(Icons.add_shopping_cart),label:const Text('افزودن به سبد خرید'))])));}}
class AboutPage extends StatelessWidget{const AboutPage({super.key});@override Widget build(BuildContext c)=>const InfoPage('درباره چایسا',['در حال حاضر فقط محصولات باکیفیت شرکت Taksoo در چایسا عرضه می‌شوند.']);}
class TutorialsPage extends StatelessWidget{const TutorialsPage({super.key});@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('ویدئوهای آموزشی چایسا')),body:ListView(padding:const EdgeInsets.all(22),children:[const Text('دیدن این آموزش‌ها به شما کمک می‌کند محصولات را بهتر بشناسید و با آگاهی بیشتر انتخاب و خرید کنید. همچنین اگر بیماری، شرایط جسمی خاص یا حساسیت دارید، پیش از مصرف محصول به مناسب‌بودن آن توجه کنید و در صورت نیاز با پزشک یا متخصص مشورت کنید.',style:TextStyle(fontSize:16,height:2)),const SizedBox(height:18),FilledButton.icon(onPressed:()=>openUrl('${site}tutorials.html'),icon:const Icon(Icons.open_in_new),label:const Text('مشاهده ویدئوهای آموزشی در سایت چایسا'))])));}
class InfoPage extends StatelessWidget{const InfoPage(this.title,this.lines,{super.key});final String title;final List<String> lines;@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:Text(title)),body:ListView(padding:const EdgeInsets.all(22),children:lines.map((s)=>Padding(padding:const EdgeInsets.only(bottom:14),child:Text(s,style:const TextStyle(fontSize:16,height:2)))).toList())));}

class MusicPage extends StatefulWidget{const MusicPage({super.key,this.initial=0});final int initial;@override State<MusicPage> createState()=>_MusicPageState();}
class _MusicPageState extends State<MusicPage>{late int n;late WebViewController web;@override void initState(){super.initState();n=widget.initial;load();}void load(){web=WebViewController()..setJavaScriptMode(JavaScriptMode.unrestricted)..loadRequest(Uri.parse('https://suno.com/embed/${tracks[n]}?autoplay=1'));}void select(int v)=>setState((){n=(v+4)%4;load();});@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('موسیقی چایسا')),body:ListView(padding:const EdgeInsets.all(15),children:[const Text('چهار قطعهٔ موسیقی چایسا',style:TextStyle(fontSize:18,color:forest,fontWeight:FontWeight.bold)),Container(height:180,margin:const EdgeInsets.symmetric(vertical:14),clipBehavior:Clip.antiAlias,decoration:BoxDecoration(borderRadius:BorderRadius.circular(12)),child:WebViewWidget(controller:web)),Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[IconButton(onPressed:()=>select(n-1),icon:const Icon(Icons.skip_previous)),Text('آهنگ ${fa('${n+1}')} از ۴'),IconButton(onPressed:()=>select(n+1),icon:const Icon(Icons.skip_next))]),...List.generate(4,(i)=>ListTile(title:Text('آهنگ ${fa('${i+1}')}'),leading:const Icon(Icons.music_note,color:gold),selected:i==n,onTap:()=>select(i)))])));}

class QuestionPage extends StatefulWidget{const QuestionPage({super.key});@override State<QuestionPage> createState()=>_QuestionState();}
class _QuestionState extends State<QuestionPage>{
 final q=TextEditingController(),first=TextEditingController(),last=TextEditingController(),telegram=TextEditingController();
 String status='';bool busy=false;
 @override void dispose(){q.dispose();first.dispose();last.dispose();telegram.dispose();super.dispose();}
 String _compact(String value)=>value.toLowerCase().replaceAll(RegExp(r'[\s\u200c\u200f\u200e.,،!؟؛:_\-]+'),'');
 String? _validate(){
  if(first.text.trim().isEmpty||last.text.trim().isEmpty)return 'تکمیل نام و نام خانوادگی الزامی است.';
  final id=telegram.text.trim().replaceFirst(RegExp(r'^@'),'');
  if(!RegExp(r'^[A-Za-z0-9_]{5,32}$').hasMatch(id))return 'لطفاً آیدی تلگرام را درست وارد کنید؛ فقط حروف انگلیسی، عدد و زیرخط مجاز است.';
  if(q.text.trim().isEmpty)return 'متن پرسش نمی‌تواند خالی باشد.';
  final raw=q.text.trim();
  final linkPattern=RegExp(r'(https?://|www\.|t\.me/|telegram\.me/|bit\.ly/|tinyurl\.com/|[a-z0-9-]+\.(com|net|org|ir|io|co)(/|\b))',caseSensitive:false);
  final normalized=_compact(raw);
  if(linkPattern.hasMatch(raw)||normalized.contains('https')||normalized.contains('www'))return 'قرار دادن لینک در متن پرسش امکان‌پذیر نیست.';
  const blocked=['کسکش','کیر','جنده','حرومزاده','مادرجنده','بیناموس','بی‌شرف','گوه‌خور','کثافت','لاشی'];
  final compactBlocked=blocked.map(_compact);
  if(compactBlocked.any((word)=>normalized.contains(word)))return 'استفاده از الفاظ توهین‌آمیز مجاز نیست.';
  return null;
 }
 Future<void> send()async{
  final error=_validate();if(error!=null){setState(()=>status=error);return;}
  setState((){busy=true;status='در حال ارسال...';});
  try{
   final h=HttpClient();final r=await h.postUrl(Uri.parse(questionApi));r.headers.contentType=ContentType.json;
   r.write(jsonEncode({'message':'درخواست جدید از اپلیکیشن چایسا\\n\\nنام و نام خانوادگی: ${first.text.trim()} ${last.text.trim()}\\nآیدی تلگرام: @${telegram.text.trim().replaceFirst(RegExp(r'^@'), '')}\\n\\nمتن پرسش:\\n${q.text.trim()}'}));
   final res=await r.close();final body=jsonDecode(await res.transform(utf8.decoder).join());h.close();
   if(res.statusCode<200||res.statusCode>=300||body['ok']!=true)throw Exception();
   setState((){status='پرسشت با موفقیت ثبت شد. همکاران چایسا از طریق تلگرام پاسخ می‌دن.';q.clear();telegram.clear();});
  }catch(_){setState(()=>status='ارسال ناموفق بود؛ اتصال اینترنت را بررسی کن و دوباره تلاش کن.');}
  finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('پرسش از شما، پاسخ از ما')),body:ListView(padding:const EdgeInsets.all(18),children:[
  const Text('سؤال، ابهام یا پیشنهادت رو برامون بنویس. همکاران چایسا بررسی می‌کنن و پاسخ رو در تلگرام می‌فرستن.',style:TextStyle(height:1.9)),
  const SizedBox(height:15),TextField(controller:first,decoration:const InputDecoration(labelText:'نام *')),const SizedBox(height:10),TextField(controller:last,decoration:const InputDecoration(labelText:'نام خانوادگی *')),
  const SizedBox(height:10),Row(children:[Container(padding:const EdgeInsets.symmetric(horizontal:16,vertical:17),decoration:BoxDecoration(color:const Color(0xFFFFF0E8),borderRadius:BorderRadius.circular(12)),child:const Text('@',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold,color:forest))),const SizedBox(width:8),Expanded(child:TextField(controller:telegram,decoration:const InputDecoration(labelText:'آیدی تلگرام *',hintText:'username',helperText:'بدون علامت @ وارد کن')))]),
  const SizedBox(height:12),TextField(controller:q,maxLength:2000,maxLines:4,decoration:const InputDecoration(labelText:'متن پرسش *',alignLabelWithHint:true)),
  const SizedBox(height:10),const Text('ارسال لینک و محتوای توهین‌آمیز مجاز نیست. اطلاعات شما فقط برای پاسخ‌گویی به همین درخواست استفاده می‌شه.',style:TextStyle(fontSize:12,color:muted,height:1.8)),
  const SizedBox(height:12),FilledButton(onPressed:busy?null:send,child:Text(busy?'در حال ارسال...':'ارسال پرسش')),
  if(status.isNotEmpty)Padding(padding:const EdgeInsets.only(top:10),child:Text(status,textAlign:TextAlign.center,style:const TextStyle(height:1.8)))
 ])));
}

const inviteText={'luxury':'با سلیقه‌ای از جنس آرامش، به دنیای عطرها و طعم‌های منتخب چایسا دعوتی. امیدواریم این همراهی برایت دل‌نشین و به‌یادماندنی باشد.','friendly':'گفتیم یک گوشه دنج از دنیای چایسا را با تو قسمت کنیم. بیا تا از عطر چای و طعم لحظه‌های خوب، کنار هم لذت ببریم.','art':'گاهی یک عطر، پنجره‌ای به خاطره‌ای دور است؛ و گاهی یک فنجان، آغاز یک روایت تازه. به روایت چایسا خوش آمدی.','religious':'امیدواریم روزگارت سرشار از آرامش، تندرستی و برکت باشد. خوشحالیم که می‌توانیم گوشه‌ای از لحظه‌های خوبت را با چایسا همراه شویم.','mystic':'در میان شتاب روزگار، گاهی یک مکث کوتاه کافی‌ست؛ یک عطر، یک فنجان، و بازگشت به روشنایی درون. به خلوت دل‌نشین چایسا دعوتی.','humor':'ورود به چایسا ممکن است باعث لبخند، انتخاب‌های خوشمزه و دلتنگی برای یک فنجان دیگر شود! مسئولیت این اتفاقات با خودت؛ ما فقط دعوتت کردیم.'};
const inviteLabels={'luxury':'لوکس و رسمی','friendly':'صمیمی و دوستانه','art':'هنری و شاعرانه','religious':'مذهبی و معنوی','mystic':'عارفانه و تأمل‌برانگیز','humor':'طنز و شوخ‌طبعانه'};
class InvitePage extends StatelessWidget {
  const InvitePage({super.key});

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('کارت پستال و دعوت‌نامه')),
          body: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              const Text(
                'برای ساخت و ارسال دعوت‌نامه و کارت‌پستال، وارد بخش مربوط در وب‌سایت چایسا شو.',
                style: TextStyle(fontSize: 16, height: 2),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => openUrl('${site}invitation-maker.html'),
                icon: const Icon(Icons.open_in_new),
                label: const Text('ورود به بخش دعوت‌نامه در سایت'),
              ),
            ],
          ),
        ),
      );
}

class ExitPage extends StatelessWidget{const ExitPage({super.key});@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(backgroundColor:forest,body:Center(child:Container(margin:const EdgeInsets.all(22),padding:const EdgeInsets.all(28),decoration:BoxDecoration(border:Border.all(color:gold),borderRadius:BorderRadius.circular(25)),child:Column(mainAxisSize:MainAxisSize.min,children:[Image.asset('assets/chaysa_logo.png',height:70),const SizedBox(height:20),const Text('فعلاً خداحافظ 😢',style:TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.bold)),const Text('... ولی قول بده زود برگردی 🙏',style:TextStyle(color:Color(0xFFF4A6A8),fontSize:19)),const SizedBox(height:20),OutlinedButton(onPressed:()=>SystemNavigator.pop(),style:OutlinedButton.styleFrom(foregroundColor:gold,side:const BorderSide(color:gold)),child:const Text('خدا به همراهت'))])))));}
