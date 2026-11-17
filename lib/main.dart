import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main()=>runApp(const ChaysaApp());
const forest=Color(0xFF173B2B), green=Color(0xFF244B37), gold=Color(0xFFB99B55), paper=Color(0xFFF7F5EF), ink=Color(0xFF26372B), muted=Color(0xFF777777);
const site='https://chaysa.up.railway.app/';
const orderUrl='${site}products.html#products';
const questionApi='${site}api/questions';
const tracks=['c5f7a061-299b-4b1d-a8f4-06743f2aa292','bd6ae157-548b-4b59-a459-7a4b30d97352','69996b36-0658-42e4-8955-d05a9247e799','54319a6b-bb2b-4d49-a1bc-6e04ef23f887'];

final mainShellKey=GlobalKey<_MainShellState>();
class ChaysaApp extends StatelessWidget { const ChaysaApp({super.key}); @override Widget build(BuildContext c)=>MaterialApp(title:'چایسا',debugShowCheckedModeBanner:false,theme:ThemeData(useMaterial3:true,scaffoldBackgroundColor:paper,colorScheme:ColorScheme.fromSeed(seedColor:forest,primary:forest),appBarTheme:const AppBarTheme(backgroundColor:forest,foregroundColor:Colors.white),inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.all(Radius.circular(13))))),builder:(context,child)=>Listener(onPointerDown:(_)=>mainShellKey.currentState?.react(),child:Column(children:[Expanded(child:child??const SizedBox.shrink()),CompactBottomBar(selected:mainShellKey.currentState?.tab??0,onSelect:(v)=>mainShellKey.currentState?.goTab(v))])),home:MainShell(key:mainShellKey)); }
class CompactBottomBar extends StatelessWidget { const CompactBottomBar({super.key,required this.selected,required this.onSelect}); final int selected; final ValueChanged<int> onSelect; @override Widget build(BuildContext c)=>Material(color:Colors.white,elevation:8,child:SafeArea(top:false,child:Container(height:48,decoration:const BoxDecoration(border:Border(top:BorderSide(color:Color(0xFFE8E3D8)))),child:Row(children:[_item(0,Icons.home_outlined,'خانه'),_item(1,Icons.shopping_bag_outlined,'محصولات')])))); Widget _item(int i,IconData icon,String label)=>Expanded(child:InkWell(onTap:()=>onSelect(i),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon,size:19,color:selected==i?forest:muted),Text(label,style:TextStyle(fontSize:10,color:selected==i?forest:muted,fontWeight:selected==i?FontWeight.bold:FontWeight.normal))]))); }

class Product { const Product(this.category,this.name,this.code,this.price,{this.priceVerified=false}); final String category,name,code; final int price; final bool priceVerified; String get priceText=>'${price.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'),(_)=>',')} تومان'; }

List<Product> parseStoreProducts(dynamic payload){
 if(payload is! List) return <Product>[];
 final result=<Product>[];
 for(final row in payload){
  if(row is! Map<String,dynamic>) continue;
  if(row['active']==false) continue;
  final name=(row['name']??'').toString().trim();
  final category=(row['category']??'').toString().trim();
  final sku=(row['sku']??'').toString().trim();
  final rawPrice=row['price'];
  final price=rawPrice is num?rawPrice.toInt():int.tryParse(rawPrice?.toString()??'')??0;
  if(name.isEmpty||category.isEmpty||sku.isEmpty||price<=0) continue;
  result.add(Product(category,name,sku,price,priceVerified:true));
 }
 return result;
}
Map<String,String> buildQuestionPayload({required String firstName,required String lastName,required String question,required String telegramUsername}) => {
 'firstName':firstName.trim(),
 'lastName':lastName.trim(),
 'question':question.trim(),
 'telegramUsername':telegramUsername.trim().replaceFirst(RegExp(r'^@'), ''),
};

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
 int tab=0,track=0; String category='همه',query=''; List<Product> products=fallbackCatalog(); Map<String,int> cart={}; bool synced=false,showMore=false; DateTime now=DateTime.now(); late Timer timer; String customerName='',mascotLine=''; bool mascotForward=false; OverlayEntry? _mascotOverlay;
 @override void initState(){super.initState();timer=Timer.periodic(const Duration(seconds:1),(_){if(mounted)setState(()=>now=DateTime.now());});_loadCustomerIdentity();sync();_recordAppOpen();}
 Future<void> _recordAppOpen() async {
  try {
   final prefs=await SharedPreferences.getInstance();
   var installationId=prefs.getString('chaysa_analytics_installation_id');
   if(installationId==null||installationId.length<16){
    const chars='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random=math.Random.secure();
    installationId=List.generate(32,(_)=>chars[random.nextInt(chars.length)]).join();
    await prefs.setString('chaysa_analytics_installation_id',installationId);
   }
   final client=HttpClient()..connectionTimeout=const Duration(seconds:5);
   try {
    final request=await client.postUrl(Uri.parse('${site}api/analytics/apk-open')).timeout(const Duration(seconds:7));
    request.headers.contentType=ContentType.json;
    request.write(jsonEncode({'installationId':installationId}));
    final response=await request.close().timeout(const Duration(seconds:7));
    await response.drain<void>();
   } finally { client.close(force:true); }
  } catch (_) { /* Analytics must never interrupt app startup. */ }
 }
 @override void dispose(){timer.cancel();_mascotOverlay?.remove();super.dispose();}
 void react([String? line]){
  if(!mounted)return;
  setState((){mascotForward=true;mascotLine=line??'';});
  _mascotOverlay?.remove();
  _mascotOverlay=OverlayEntry(builder:(ctx)=>Positioned(
   left:12,bottom:74,
   child:Material(color:Colors.transparent,child:Container(
    padding:const EdgeInsets.symmetric(horizontal:12,vertical:8),
    decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18),border:Border.all(color:gold),boxShadow:[BoxShadow(color:forest.withOpacity(.16),blurRadius:12)]),
    child:Row(mainAxisSize:MainAxisSize.min,children:[
     if(mascotLine.isNotEmpty)ConstrainedBox(constraints:const BoxConstraints(maxWidth:190),child:Text(mascotLine,style:const TextStyle(color:forest,fontSize:12,height:1.6,fontWeight:FontWeight.w600))),
     if(mascotLine.isNotEmpty)const SizedBox(width:7),
     ChaysaMascot(size:62,surprised:mascotForward)
    ])
   ))
  ));
  Overlay.of(context,rootOverlay:true).insert(_mascotOverlay!);
  Future.delayed(const Duration(milliseconds:1150),(){
   if(mounted){_mascotOverlay?.remove();_mascotOverlay=null;setState(()=>mascotForward=false);}
  });
 }
 Future<void> _loadCustomerIdentity()async{final prefs=await SharedPreferences.getInstance();final saved=prefs.getString('chaysa_customer_name');if(saved!=null&&saved.trim().isNotEmpty){if(mounted)setState(()=>customerName=saved.trim());return;}if(prefs.getBool('chaysa_name_prompt_skipped')==true)return;WidgetsBinding.instance.addPostFrameCallback((_)async{await Future.delayed(const Duration(milliseconds:500));if(!mounted)return;final controller=TextEditingController();final value=await showDialog<String>(context:context,barrierDismissible:false,builder:(ctx)=>Directionality(textDirection:TextDirection.rtl,child:AlertDialog(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24)),content:Column(mainAxisSize:MainAxisSize.min,children:[const ChaysaMascot(size:104,surprised:false),const SizedBox(height:8),const Text('سلام! خیلی خوش اومدی به چایسا ☕',textAlign:TextAlign.center,style:TextStyle(fontWeight:FontWeight.bold,color:forest,fontSize:17)),const SizedBox(height:8),const Text('میشه اسمت رو اینجا بنویسی تا از این به بعد با اسم خودت صدات کنم؟ قول می‌دم فقط برای صمیمی‌تر شدن گفت‌وگومونه!',textAlign:TextAlign.center,style:TextStyle(height:1.8)),const SizedBox(height:14),TextField(controller:controller,autofocus:true,textCapitalization:TextCapitalization.words,decoration:const InputDecoration(hintText:'اسم شما',prefixIcon:Icon(Icons.person_outline))),]),actionsAlignment:MainAxisAlignment.spaceBetween,actions:[TextButton(onPressed:()=>Navigator.pop(ctx,''),child:const Text('× رد کردن')),FilledButton(onPressed:()=>Navigator.pop(ctx,controller.text.trim()),child:const Text('ثبت اسم'))])));controller.dispose();if(!mounted)return;if(value!=null&&value.trim().isNotEmpty){await prefs.setString('chaysa_customer_name',value.trim());setState(()=>customerName=value.trim());react('${value.trim()} جان، خوش اومدی! بفرما چایی ☕');}else{await prefs.setBool('chaysa_name_prompt_skipped',true);}});}
 Future<void> sync()async{final h=HttpClient()..connectionTimeout=const Duration(seconds:8);try{final req=await h.getUrl(Uri.parse('${site}api/products'));req.headers.set(HttpHeaders.acceptHeader,'application/json');final res=await req.close().timeout(const Duration(seconds:12));if(res.statusCode!=200)return;final body=await res.transform(utf8.decoder).join();final payload=jsonDecode(body);final found=parseStoreProducts(payload);if(found.isNotEmpty&&mounted)setState((){products=found;synced=true;});}catch(_){}finally{h.close(force:true);}}
 List<Product> get visible=>products.where((p)=>(category=='همه'||p.category==category)&&(query.isEmpty||p.name.contains(query)||p.code.contains(query)||p.category.contains(query))).toList();
 void push(Widget p)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>p));
 void addToCart(Product p){if(!p.priceVerified){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('ابتدا فهرست و قیمت‌ها را به‌روز کنید.')));return;}setState(()=>cart[p.code]=(cart[p.code]??0)+1);react('به سبد خرید اضافه شد.');}
 void openCart()=>push(CartPage(products:products,initialCart:Map<String,int>.from(cart),onCartChanged:(v)=>setState(()=>cart=Map<String,int>.from(v)),onCheckout:(v)=>push(CheckoutPage(products:products,cart:Map<String,int>.from(v),onOrderRegistered:(){if(mounted)setState(()=>cart.clear());}))));
 void goTab(int v){if(!mounted)return;setState(()=>tab=v);Navigator.of(context).popUntil((route)=>route.isFirst);}
 @override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:Row(children:[Image.asset('assets/chaysa_logo.png',width:92,height:44),const SizedBox(width:6),const Text('چایسا',style:TextStyle(fontSize:15,fontWeight:FontWeight.bold))]),actions:[IconButton(tooltip:'سبد خرید',onPressed:openCart,icon:Badge(label:Text(fa('${cart.values.fold<int>(0,(a,b)=>a+b)}')),isLabelVisible:cart.isNotEmpty,child:const Icon(Icons.shopping_cart_outlined))),SizedBox(width:172,child:Padding(padding:const EdgeInsets.symmetric(vertical:7),child:TextField(textDirection:TextDirection.rtl,onChanged:(v)=>setState(()=>query=v),onSubmitted:(_)=>setState(()=>tab=1),decoration:InputDecoration(hintText:'جست‌وجو',prefixIcon:const Icon(Icons.search,size:20),contentPadding:const EdgeInsets.symmetric(vertical:0,horizontal:8),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(22),borderSide:BorderSide.none)))))]),body:IndexedStack(index:tab,children:[home(),productList()]))); 
 Widget home()=>ListView(padding:const EdgeInsets.all(16),children:[
  ChaysaCompanionCard(name:customerName,message:mascotLine.isEmpty?(customerName.isEmpty?'سلام! به چایسا خوش اومدی. دوست داری با چه اسمی صدات کنم؟':'${customerName} جان، بفرما چایی! نوش جان ☕'):mascotLine,forward:mascotForward),
  const SizedBox(height:16),
  Row(mainAxisAlignment:MainAxisAlignment.center,children:[_calendarFace(),const SizedBox(width:16),_analogClock()]),
  const SizedBox(height:18),
  Image.asset('assets/chaysa_logo.png',height:82,fit:BoxFit.contain),
  const SizedBox(height:8),
  Container(padding:const EdgeInsets.symmetric(horizontal:16,vertical:10),decoration:BoxDecoration(border:Border.all(color:gold.withOpacity(.7)),borderRadius:BorderRadius.circular(14),color:const Color(0xFFFFFCF4)),child:const Text('از عطر چای و دمنوش تا طعم دل‌نشین ادویه؛ چایسا فروشگاهی برای طعم‌های تازه و انتخابی آگاهانه است.',textAlign:TextAlign.center,style:TextStyle(fontSize:14,height:1.9,color:forest,fontWeight:FontWeight.w600))),
  const SizedBox(height:22),
  FilledButton.icon(onPressed:(){react('بریم سراغ طعم‌های تازه؟');setState(()=>tab=1);},icon:const Icon(Icons.shopping_bag_outlined),label:const Text('مشاهده محصولات')),
  const SizedBox(height:10),
  OutlinedButton.icon(onPressed:(){react('کدوم امکان رو با هم امتحان کنیم؟');setState(()=>showMore=!showMore);},icon:Icon(showMore?Icons.expand_less:Icons.expand_more),label:const Text('امکانات بیشتر')),
  AnimatedCrossFade(duration:const Duration(milliseconds:220),crossFadeState:showMore?CrossFadeState.showFirst:CrossFadeState.showSecond,firstChild:Column(children:[
   _more(Icons.card_giftcard,'دعوت دوستان',()=>push(const InvitePage())),
   _more(Icons.question_answer,'پرسش و پاسخ',()=>push(const QuestionPage())),
   _more(Icons.storefront,'درباره ما',()=>push(const AboutPage())),
   _more(Icons.ondemand_video,'ویدئوهای آموزشی',()=>push(const TutorialsPage())),
   _more(Icons.music_note,'موسیقی چایسا',()=>push(const MusicPage())),
  ]),secondChild:const SizedBox.shrink()),
  const SizedBox(height:12),
  Align(alignment:Alignment.center,child:IconButton(tooltip:'موسیقی چایسا',onPressed:(){react('یه موسیقی دل‌نشین مهمونت کنم؟');push(const MusicPage());},icon:const Icon(Icons.music_note,color:gold,size:22))),
  const SizedBox(height:8),
  OutlinedButton.icon(onPressed:(){react('هنوز زوده برای خداحافظی!');SystemNavigator.pop();},icon:const Icon(Icons.exit_to_app),label:const Text('خروج از فروشگاه')),
  const SizedBox(height:18),
  const Center(child:Text('CHAYSA | چایسا',style:TextStyle(color:forest,fontWeight:FontWeight.bold)))
 ]);
 Widget _calendarFace()=>Container(width:116,height:116,decoration:BoxDecoration(shape:BoxShape.circle,color:forest,border:Border.all(color:gold,width:2),boxShadow:[BoxShadow(color:forest.withOpacity(.12),blurRadius:8)]),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Text('تقویم',style:TextStyle(color:Color(0xFFF0D58C),fontSize:11)),Text(jalaliDate(now),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:13)),const SizedBox(height:3),Text(fa('${now.year}/${now.month.toString().padLeft(2,'0')}/${now.day.toString().padLeft(2,'0')}'),style:const TextStyle(color:Colors.white70,fontSize:10))]));
 Widget _analogClock()=>SizedBox(width:116,height:116,child:CustomPaint(painter:ClockFacePainter(now)));
 Widget _more(IconData i,String t,VoidCallback f)=>Card(color:Colors.white,child:ListTile(leading:Icon(i,color:gold),title:Text(t),trailing:const Icon(Icons.chevron_left),onTap:(){final line=t=='دعوت دوستان'?'دوستات رو هم به چایسا دعوت می‌کنی؟':t=='پرسش و پاسخ'?'سؤالی داری؟ من گوش می‌دم!':t=='ویدئوهای آموزشی'?'بیا با هم بیشتر یاد بگیریم!':t=='موسیقی چایسا'?'یه موسیقی دل‌نشین گوش کنیم؟':'بیا بیشتر با چایسا آشنا شو!';react(line);f();}));
 Widget card(Product p)=>Padding(padding:const EdgeInsets.only(bottom:8),child:Card(color:Colors.white,elevation:0,child:ListTile(onTap:(){react('دوست داری دربارهٔ ${p.name} بیشتر بدونی؟');push(ProductPage(p,onAdd:()=>addToCart(p)));},leading:CircleAvatar(backgroundColor:const Color(0xFFE5EADC),child:Text(p.category=='چای'?'🍵':p.category=='دمنوش'?'🌿':'🫙')),title:Text(p.name,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text('شناسه کالا: ${p.code}',style:const TextStyle(fontSize:11)),trailing:Text(p.priceVerified?p.priceText:'قیمت به‌روز نیست',style:const TextStyle(color:forest,fontWeight:FontWeight.bold)))));
 Widget filters()=>SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:['همه','چای','دمنوش','ادویه'].map((v)=>Padding(padding:const EdgeInsets.only(left:6),child:ChoiceChip(label:Text(v),selected:category==v,onSelected:(_)=>setState(()=>category=v)))).toList()));
 Widget productList()=>Column(children:[Padding(padding:const EdgeInsets.all(15),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('محصولات چایسا',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold,color:forest)),const Text('انتخابی تازه برای هر سلیقه'),const SizedBox(height:10),filters(),Text('${fa('${visible.length}')} محصول · ${synced?'قیمت و فهرست همگام با فروشگاه':'قیمت و موجودی تأیید نشده'}',style:const TextStyle(fontSize:11,color:muted))])),Expanded(child:ListView(padding:const EdgeInsets.symmetric(horizontal:15),children:visible.map(card).toList()))]);
 Widget searchPage()=>Column(children:[Padding(padding:const EdgeInsets.all(15),child:Column(children:[const Text('جست‌وجو در چایسا',style:TextStyle(fontSize:22,color:forest,fontWeight:FontWeight.bold)),TextField(onChanged:(v)=>setState(()=>query=v),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'نام محصول یا شناسه کالا')),const SizedBox(height:8),filters()])),Expanded(child:ListView(padding:const EdgeInsets.symmetric(horizontal:15),children:visible.isEmpty?[const Text('نتیجه‌ای پیدا نشد.')]:visible.map(card).toList()))]);

}


class ChaysaCompanionCard extends StatelessWidget{
 const ChaysaCompanionCard({super.key,required this.name,required this.message,required this.forward});
 final String name,message; final bool forward;
 @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:10),decoration:BoxDecoration(color:const Color(0xFFFFFCF4),borderRadius:BorderRadius.circular(22),border:Border.all(color:gold.withOpacity(.55)),boxShadow:[BoxShadow(color:forest.withOpacity(.06),blurRadius:12,offset:const Offset(0,4))]),child:Row(children:[Expanded(child:AnimatedSwitcher(duration:const Duration(milliseconds:180),child:Text(message,key:ValueKey(message),textAlign:TextAlign.center,style:const TextStyle(color:forest,fontSize:13,height:1.9,fontWeight:FontWeight.w600)))),const SizedBox(width:8),AnimatedSlide(offset:forward?const Offset(-.16,-.04):Offset.zero,duration:const Duration(milliseconds:220),curve:Curves.easeOutBack,child:AnimatedScale(scale:forward?1.12:1,duration:const Duration(milliseconds:220),curve:Curves.easeOutBack,child:ChaysaMascot(size:92,surprised:forward)))]));
}
class ChaysaMascot extends StatelessWidget{
 const ChaysaMascot({super.key,this.size=100,this.surprised=false}); final double size; final bool surprised;
 @override Widget build(BuildContext context)=>SizedBox(width:size,height:size,child:CustomPaint(painter:ChaysaMascotPainter(surprised)));
}
class ChaysaMascotPainter extends CustomPainter{
 ChaysaMascotPainter(this.surprised); final bool surprised;
 @override void paint(Canvas canvas,Size size){
  final w=size.width,h=size.height; final center=w*.49;
  final shadow=Paint()..color=forest.withOpacity(.13)..maskFilter=const MaskFilter.blur(BlurStyle.normal,5);
  canvas.drawOval(Rect.fromCenter(center:Offset(center,h*.88),width:w*.66,height:h*.10),shadow);
  final handle=Paint()..shader=const LinearGradient(colors:[Color(0xFFE8D4A4),Color(0xFFB99B55),Color(0xFFE9D8B5)]).createShader(Rect.fromLTWH(w*.66,h*.34,w*.27,h*.39))..style=PaintingStyle.stroke..strokeWidth=w*.085;
  canvas.drawOval(Rect.fromLTWH(w*.66,h*.36,w*.26,h*.36),handle);
  final body=RRect.fromRectAndRadius(Rect.fromLTWH(w*.13,h*.28,w*.62,h*.53),Radius.circular(w*.16));
  final cup=Paint()..shader=const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFFFFDF6),Color(0xFFE7D8B8),Color(0xFFB99B55)]).createShader(Rect.fromLTWH(w*.13,h*.28,w*.62,h*.53));
  canvas.drawRRect(body,cup);
  final rim=Paint()..color=const Color(0xFFB99B55)..style=PaintingStyle.stroke..strokeWidth=2;
  canvas.drawOval(Rect.fromLTWH(w*.13,h*.25,w*.62,h*.12),rim);
  final tea=Paint()..shader=const LinearGradient(colors:[Color(0xFF6B4326),Color(0xFFB77A35)]).createShader(Rect.fromLTWH(w*.18,h*.28,w*.52,h*.08));
  canvas.drawOval(Rect.fromLTWH(w*.18,h*.28,w*.52,h*.075),tea);
  final eye=Paint()..color=forest;
  final eyeY=h*(surprised ? .49 : .52);
  for(final x in [w*.32,w*.55]){canvas.drawCircle(Offset(x,eyeY),w*(surprised ? .036 : .027),eye);if(surprised)canvas.drawCircle(Offset(x-w*.009,eyeY-w*.012),w*.012,Paint()..color=Colors.white);}
  final brow=Paint()..color=forest..strokeWidth=2.2..strokeCap=StrokeCap.round;
  canvas.drawLine(Offset(w*.27,eyeY-h*.075),Offset(w*.37,eyeY-h*.09),brow);
  canvas.drawLine(Offset(w*.50,eyeY-h*.09),Offset(w*.60,eyeY-h*.075),brow);
  final mouth=Paint()..color=const Color(0xFF8B4A36)..style=PaintingStyle.stroke..strokeWidth=2.5..strokeCap=StrokeCap.round;
  if(surprised){canvas.drawOval(Rect.fromCenter(center:Offset(w*.44,h*.66),width:w*.075,height:h*.10),Paint()..color=const Color(0xFF8B4A36));}
  else{canvas.drawArc(Rect.fromCenter(center:Offset(w*.44,h*.61),width:w*.18,height:h*.12),.15,math.pi-.3,false,mouth);}
  final steam=Paint()..color=gold.withOpacity(.75)..style=PaintingStyle.stroke..strokeWidth=2..strokeCap=StrokeCap.round;
  for(int i=0;i<2;i++){final path=Path()..moveTo(w*(.36+i*.16),h*.22)..cubicTo(w*(.29+i*.16),h*.15,w*(.44+i*.16),h*.11,w*(.37+i*.16),h*.045);canvas.drawPath(path,steam);}
  final saucer=Paint()..color=const Color(0xFFB99B55).withOpacity(.8);
  canvas.drawOval(Rect.fromCenter(center:Offset(center,h*.83),width:w*.72,height:h*.075),saucer);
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
class ProductPage extends StatelessWidget{
 const ProductPage(this.p,{super.key,this.onAdd});final Product p;final VoidCallback? onAdd;
 @override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('جزئیات محصول')),body:ListView(padding:const EdgeInsets.all(20),children:[
  Center(child:Text(p.category=='چای'?'🍵':p.category=='دمنوش'?'🌿':'🫙',style:const TextStyle(fontSize:80))),
  Text(p.name,style:const TextStyle(fontSize:23,color:forest,fontWeight:FontWeight.bold)),
  Text('دسته‌بندی: ${p.category}'),Text('شناسه کالا: ${p.code}'),
  Text(p.priceVerified?p.priceText:'قیمت و موجودی پس از اتصال به فروشگاه قابل تأیید است',style:const TextStyle(fontSize:16,color:forest,fontWeight:FontWeight.bold)),
  const SizedBox(height:18),
  const Text('قیمت نمایش‌داده‌شده از فروشگاه دریافت شده است. مبلغ نهایی هنگام ثبت سفارش دوباره در سرور محاسبه می‌شود.',style:TextStyle(height:1.9)),
  const SizedBox(height:14),
  FilledButton.icon(onPressed:onAdd,icon:const Icon(Icons.add_shopping_cart),label:const Text('افزودن به سبد خرید')),
 ])));
}

class CartPage extends StatefulWidget{
 const CartPage({super.key,required this.products,required this.initialCart,required this.onCartChanged,required this.onCheckout});
 final List<Product> products;final Map<String,int> initialCart;
 final ValueChanged<Map<String,int>> onCartChanged;final ValueChanged<Map<String,int>> onCheckout;
 @override State<CartPage> createState()=>_CartPageState();
}
class _CartPageState extends State<CartPage>{
 late Map<String,int> quantities;
 @override void initState(){super.initState();quantities=Map<String,int>.from(widget.initialCart);}
 Product? _product(String sku){for(final p in widget.products){if(p.code==sku)return p;}return null;}
 void _setQty(String sku,int qty){setState((){if(qty<1){quantities.remove(sku);}else{quantities[sku]=qty;}});widget.onCartChanged(Map<String,int>.from(quantities));}
 int get total=>quantities.entries.fold(0,(sum,e){final p=_product(e.key);return sum+(p==null?0:p.price*e.value);});
 @override Widget build(BuildContext context)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('سبد خرید')),body:quantities.isEmpty?const Center(child:Text('سبد خرید شما خالی است.')):Column(children:[
  Expanded(child:ListView(padding:const EdgeInsets.all(14),children:quantities.entries.map((entry){
   final p=_product(entry.key);if(p==null)return const SizedBox.shrink();
   return Card(color:Colors.white,child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(p.name,style:const TextStyle(fontWeight:FontWeight.bold,color:forest)),const SizedBox(height:5),Text(p.priceText),
    Row(children:[
     IconButton(tooltip:'کاهش تعداد',onPressed:()=>_setQty(entry.key,entry.value-1),icon:const Icon(Icons.remove_circle_outline)),
     Text(fa('${entry.value}'),style:const TextStyle(fontWeight:FontWeight.bold)),
     IconButton(tooltip:'افزایش تعداد',onPressed:entry.value>=99?null:()=>_setQty(entry.key,entry.value+1),icon:const Icon(Icons.add_circle_outline)),
     const Spacer(),
     Text('${(p.price*entry.value).toString().replaceAllMapped(RegExp(r'\\B(?=(\\d{3})+(?!\\d))'),(_)=>',')} تومان',style:const TextStyle(fontWeight:FontWeight.bold,color:forest)),
     IconButton(tooltip:'حذف کالا',onPressed:()=>_setQty(entry.key,0),icon:const Icon(Icons.delete_outline,color:Colors.redAccent)),
    ])
   ])));
  }).toList())),
  SafeArea(top:false,child:Container(padding:const EdgeInsets.all(16),color:Colors.white,child:Column(children:[
   Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[const Text('جمع تقریبی'),Text('${total.toString().replaceAllMapped(RegExp(r'\\B(?=(\\d{3})+(?!\\d))'),(_)=>',')} تومان',style:const TextStyle(fontWeight:FontWeight.bold,color:forest,fontSize:17))]),
   const SizedBox(height:6),const Text('قیمت نهایی هر کالا هنگام ثبت سفارش از سرور خوانده و محاسبه می‌شود.',style:TextStyle(fontSize:11,color:muted)),
   const SizedBox(height:10),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>widget.onCheckout(Map<String,int>.from(quantities)),icon:const Icon(Icons.receipt_long),label:const Text('ادامه و ثبت سفارش'))),
  ]))),
 ])));
}


Map<String,dynamic> buildOrderPayload({required Map<String,String> customer,required Map<String,int> cart,required String termsAcceptedAt})=>{
 'customer':customer,
 'items':cart.entries.map((e)=>{'sku':e.key,'qty':e.value}).toList(),
 'termsAccepted':true,
 'termsAcceptedAt':termsAcceptedAt,
};

String normalizeOrderDigits(String value)=>value.replaceAllMapped(RegExp(r'[۰-۹٠-٩]'),(m){
 final ch=m.group(0)!;final faDigits='۰۱۲۳۴۵۶۷۸۹'.indexOf(ch);if(faDigits>=0)return '$faDigits';
 final arDigits='٠١٢٣٤٥٦٧٨٩'.indexOf(ch);return arDigits>=0?'$arDigits':ch;
});

class CheckoutPage extends StatefulWidget{
 const CheckoutPage({super.key,required this.products,required this.cart,required this.onOrderRegistered});
 final List<Product> products;final Map<String,int> cart;final VoidCallback onOrderRegistered;
 @override State<CheckoutPage> createState()=>_CheckoutPageState();
}
class _CheckoutPageState extends State<CheckoutPage>{
 final formKey=GlobalKey<FormState>();
 final name=TextEditingController(),family=TextEditingController(),contact=TextEditingController(),messengerId=TextEditingController(),province=TextEditingController(),city=TextEditingController(),address=TextEditingController(),postal=TextEditingController(),notes=TextEditingController();
 String messenger='';bool accepted=false,busy=false,registered=false;String status='',invoice='';
 @override void dispose(){for(final c in [name,family,contact,messengerId,province,city,address,postal,notes]){c.dispose();}super.dispose();}
 Product? _product(String sku){for(final p in widget.products){if(p.code==sku)return p;}return null;}
 int get estimatedTotal=>widget.cart.entries.fold(0,(sum,e){final p=_product(e.key);return sum+(p==null?0:p.price*e.value);});
 String? _required(String? value)=>value==null||value.trim().isEmpty?'این فیلد الزامی است.':null;
 String? _validatePostal(String? value){final digits=normalizeOrderDigits(value??'').replaceAll(RegExp(r'[^0-9]'),'');return RegExp(r'^\d{10}).hasMatch(digits)?null:'کد پستی باید دقیقاً ۱۰ رقم باشد.';}
 String? _validateMessenger(String? value){
  final id=(value??'').trim();
  if(messenger=='telegram'&&!RegExp(r'^-?\d{5,20}).hasMatch(id))return 'شناسه عددی گفت‌وگوی تلگرام را وارد کنید.';
  if(messenger=='rubika'&&!RegExp(r'^[A-Za-z0-9_-]{12,80}$').hasMatch(id))return 'شناسه دریافتی از ربات روبیکا را وارد کنید.';
  return messenger.isEmpty?'پیام‌رسان را انتخاب کنید.':null;
 }
 Future<void> submit()async{
  if(busy||registered)return;
  if(!formKey.currentState!.validate())return;
  if(!accepted){setState(()=>status='برای ثبت سفارش، تأیید صحت اطلاعات الزامی است.');return;}
  setState((){busy=true;status='در حال ثبت سفارش...';});
  final customer=<String,String>{
   'name':name.text.trim(),'family':family.text.trim(),'contact':contact.text.trim(),
   'messengerPlatform':messenger,'messengerId':messengerId.text.trim(),
   'province':province.text.trim(),'city':city.text.trim(),'address':address.text.trim(),
   'postal':normalizeOrderDigits(postal.text).replaceAll(RegExp(r'[^0-9]'),''),
   'notes':notes.text.trim().isEmpty?'ندارد':notes.text.trim(),
  };
  final payload=buildOrderPayload(customer:customer,cart:widget.cart,termsAcceptedAt:DateTime.now().toUtc().toIso8601String());
  final client=HttpClient()..connectionTimeout=const Duration(seconds:8);
  try{
   final request=await client.postUrl(Uri.parse('${site}api/orders')).timeout(const Duration(seconds:12));
   request.headers.contentType=ContentType.json;request.headers.set(HttpHeaders.acceptHeader,'application/json');
   request.write(jsonEncode(payload));
   final response=await request.close().timeout(const Duration(seconds:20));
   final textBody=await response.transform(utf8.decoder).join();
   dynamic decoded;try{decoded=jsonDecode(textBody);}catch(_){decoded=null;}
   if(decoded is! Map||response.statusCode<200||response.statusCode>=300||decoded['ok']!=true)throw Exception(decoded is Map?(decoded['error']?.toString()??'ثبت سفارش انجام نشد.'):'پاسخ معتبر از سرور دریافت نشد.');
   final orderId=(decoded['orderId']??'').toString();
   if(orderId.isEmpty)throw Exception('پاسخ سرور شناسه سفارش ندارد؛ پیش از تلاش مجدد با پشتیبانی چایسا هماهنگ کنید.');
   final invoiceText=(decoded['invoice']??'').toString();
   final notificationOk=decoded['notificationStatus']=='sent'&&decoded['notificationStatusSaved']==true;
   final customerOk=decoded['customerDeliveryStatus']=='sent';
   final delivery=customerOk?'فاکتور به پیام‌رسان انتخابی شما ارسال شد.':'ارسال فاکتور به پیام‌رسان انتخابی تأیید نشد؛ شناسه سفارش را نگه دارید.';
   final admin=notificationOk?'اعلان سفارش به هر دو گیرنده ارسال شد.':'سفارش ثبت شده، اما ارسال پیش‌فاکتور برای مدیران کامل تأیید نشده است.';
   if(!mounted)return;
   setState((){registered=true;busy=false;invoice=invoiceText;status='سفارش با شناسه $orderId ثبت شد. $admin $delivery سفارش را دوباره ثبت نکنید.';});
   widget.onOrderRegistered();
  }catch(error){
   if(mounted)setState((){busy=false;status='نتیجه ثبت سفارش قطعی نیست: ${error.toString().replaceFirst('Exception: ','')} اگر پاسخ سرور قطع شده باشد، ممکن است سفارش ثبت شده باشد؛ پیش از ارسال دوباره با پشتیبانی چایسا هماهنگ کنید.';});
  }finally{client.close(force:true);if(mounted&&busy)setState(()=>busy=false);}
 }
 Widget _field(TextEditingController controller,String label,{String? Function(String?)? validator,int maxLines=1,TextInputType? keyboardType,String? hint})=>Padding(padding:const EdgeInsets.only(bottom:10),child:TextFormField(controller:controller,validator:validator??_required,maxLines:maxLines,keyboardType:keyboardType,decoration:InputDecoration(labelText:label,hintText:hint,alignLabelWithHint:maxLines>1)));
 @override Widget build(BuildContext context)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('اطلاعات و ثبت سفارش')),body:Form(key:formKey,child:ListView(padding:const EdgeInsets.all(18),children:[
  const Text('اطلاعات زیر برای ثبت سفارش و هماهنگی تحویل لازم است. قیمت نهایی در سرور چایسا محاسبه می‌شود و پس از ثبت، فاکتور و شناسه سفارش صادر خواهد شد.',style:TextStyle(height:1.9)),
  const SizedBox(height:14),_field(name,'نام *'),_field(family,'نام خانوادگی *'),_field(contact,'شماره تماس *',keyboardType:TextInputType.phone),
  DropdownButtonFormField<String>(initialValue:messenger.isEmpty?null:messenger,decoration:const InputDecoration(labelText:'پیام‌رسان انتخابی *'),items:const [DropdownMenuItem(value:'telegram',child:Text('تلگرام')),DropdownMenuItem(value:'rubika',child:Text('روبیکا'))],onChanged:registered?null:(v)=>setState(()=>messenger=v??''),validator:(_)=>messenger.isEmpty?'پیام‌رسان را انتخاب کنید.':null),
  const SizedBox(height:10),_field(messengerId,'شناسه گفت‌وگو در پیام‌رسان *',validator:_validateMessenger,hint:messenger=='telegram'?'شناسه عددی تلگرام':messenger=='rubika'?'شناسه دریافتی از ربات روبیکا':'ابتدا پیام‌رسان را انتخاب کنید'),
  if(messenger=='rubika')const Padding(padding:EdgeInsets.only(bottom:10),child:Text('ربات چایسا را باز کنید و Start را بزنید؛ شناسه گفت‌وگو را از ربات دریافت و اینجا وارد کنید.',style:TextStyle(fontSize:12,color:muted))),
  _field(province,'استان *'),_field(city,'شهر *'),_field(address,'نشانی دقیق محل تحویل *',maxLines:3),_field(postal,'کد پستی ۱۰ رقمی *',keyboardType:TextInputType.number,validator:_validatePostal),_field(notes,'توضیحات تحویل * (در صورت نداشتن، «ندارد» بنویسید)',maxLines:2),
  Card(color:const Color(0xFFFFFCF4),child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   const Text('خلاصه سفارش',style:TextStyle(fontWeight:FontWeight.bold,color:forest)),
   ...widget.cart.entries.map((e){final p=_product(e.key);return Padding(padding:const EdgeInsets.symmetric(vertical:4),child:Text('${p?.name??e.key} × ${fa('${e.value}')}'));}),
   const Divider(),Text('جمع تقریبی: ${estimatedTotal.toString().replaceAllMapped(RegExp(r'\\B(?=(\\d{3})+(?!\\d))'),(_)=>',')} تومان',style:const TextStyle(fontWeight:FontWeight.bold)),
   const Text('این مبلغ قطعی نیست؛ قیمت و جمع نهایی را سرور هنگام ثبت سفارش محاسبه می‌کند.',style:TextStyle(fontSize:11,color:muted)),
  ]))),
  CheckboxListTile(value:accepted,onChanged:registered?null:(v)=>setState(()=>accepted=v??false),controlAffinity:ListTileControlAffinity.leading,title:const Text('تمام اطلاعات واردشده، از جمله نام، شماره تماس، شناسه پیام‌رسان، استان، شهر، نشانی و کد پستی را بررسی و تأیید می‌کنم. مسئولیت صحت اطلاعات بر عهده من است.',style:TextStyle(fontSize:12,height:1.7)),contentPadding:EdgeInsets.zero),
  const Text('اطلاعات برای ثبت سفارش، هماهنگی تحویل و ارسال فاکتور به پیام‌رسان انتخابی به سامانه چایسا منتقل می‌شود.',style:TextStyle(fontSize:11,color:muted,height:1.7)),
  const SizedBox(height:12),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:busy||registered?null:submit,icon:Icon(registered?Icons.check:Icons.send),label:Text(busy?'در حال ثبت...':registered?'سفارش ثبت شد':'تأیید و ارسال سفارش'))),
  if(status.isNotEmpty)Padding(padding:const EdgeInsets.only(top:12),child:Text(status,style:TextStyle(color:registered?forest:Colors.deepOrange,height:1.8,fontWeight:FontWeight.w600))),
  if(invoice.isNotEmpty)...[
   const SizedBox(height:12),const Text('فاکتور ثبت‌شده',style:TextStyle(fontWeight:FontWeight.bold,color:forest)),
   SelectableText(invoice,style:const TextStyle(height:1.7)),
   OutlinedButton.icon(onPressed:()=>Clipboard.setData(ClipboardData(text:invoice)),icon:const Icon(Icons.copy),label:const Text('کپی فاکتور')),
  ],
 ]))));
}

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
 String _compact(String value)=>value.toLowerCase().replaceAll(RegExp(r'[\\s\\u200c\\u200f\\u200e.,،!؟؛:_\\-]+'),'');
 String? _validate(){
  if(first.text.trim().isEmpty||last.text.trim().isEmpty)return 'تکمیل نام و نام خانوادگی الزامی است.';
  final id=telegram.text.trim().replaceFirst(RegExp(r'^@'),'');
  if(!RegExp(r'^[A-Za-z0-9_]{5,32}$').hasMatch(id))return 'لطفاً آیدی تلگرام را درست وارد کنید؛ فقط حروف انگلیسی، عدد و زیرخط مجاز است.';
  if(q.text.trim().isEmpty)return 'متن پرسش نمی‌تواند خالی باشد.';
  final raw=q.text.trim();
  final linkPattern=RegExp(r'(https?://|www\\.|t\\.me/|telegram\\.me/|bit\\.ly/|tinyurl\\.com/|[a-z0-9-]+\\.(com|net|org|ir|io|co)(/|\\b))',caseSensitive:false);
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
  final client=HttpClient()..connectionTimeout=const Duration(seconds:8);
  try{
   final request=await client.postUrl(Uri.parse(questionApi)).timeout(const Duration(seconds:12));
   request.headers.contentType=ContentType.json;
   request.headers.set(HttpHeaders.acceptHeader,'application/json');
   request.write(jsonEncode(buildQuestionPayload(
    firstName:first.text,
    lastName:last.text,
    question:q.text,
    telegramUsername:telegram.text,
   )));
   final response=await request.close().timeout(const Duration(seconds:15));
   final responseText=await response.transform(utf8.decoder).join();
   final body=jsonDecode(responseText);
   if(response.statusCode<200||response.statusCode>=300||body is! Map||body['ok']!=true)throw Exception();
   if(!mounted)return;
   setState((){status='پرسشت با موفقیت ثبت شد. همکاران چایسا از طریق تلگرام پاسخ می‌دن.';q.clear();telegram.clear();});
  }catch(_){
   if(mounted)setState(()=>status='ارسال ناموفق بود؛ اتصال اینترنت را بررسی کن و دوباره تلاش کن.');
  }finally{
   client.close(force:true);
   if(mounted)setState(()=>busy=false);
  }
 }
 @override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('پرسش از شما، پاسخ از ما')),body:ListView(padding:const EdgeInsets.all(18),children:[
  const Text('سؤال، ابهام یا پیشنهادت رو برامون بنویس. همکاران چایسا بررسی می‌کنن و پاسخ رو در تلگرام می‌فرستن.',style:TextStyle(height:1.9)),
  const SizedBox(height:15),TextField(controller:first,decoration:const InputDecoration(labelText:'نام *')),const SizedBox(height:10),TextField(controller:last,decoration:const InputDecoration(labelText:'نام خانوادگی *')),
  const SizedBox(height:10),Row(children:[Container(padding:const EdgeInsets.symmetric(horizontal:16,vertical:17),decoration:BoxDecoration(color:const Color(0xFFEFECE4),borderRadius:BorderRadius.circular(12)),child:const Text('@',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold,color:forest))),const SizedBox(width:8),Expanded(child:TextField(controller:telegram,decoration:const InputDecoration(labelText:'آیدی تلگرام *',hintText:'username',helperText:'بدون علامت @ وارد کن')))]),
  const SizedBox(height:12),TextField(controller:q,maxLength:2000,maxLines:4,decoration:const InputDecoration(labelText:'متن پرسش *',alignLabelWithHint:true)),
  const SizedBox(height:10),const Text('ارسال لینک و محتوای توهین‌آمیز مجاز نیست. اطلاعات شما فقط برای پاسخ‌گویی به همین درخواست استفاده می‌شه.',style:TextStyle(fontSize:12,color:muted,height:1.8)),
  const SizedBox(height:12),FilledButton(onPressed:busy?null:send,child:Text(busy?'در حال ارسال...':'ارسال پرسش')),
  if(status.isNotEmpty)Padding(padding:const EdgeInsets.only(top:10),child:Text(status,textAlign:TextAlign.center,style:const TextStyle(height:1.8)))
 ])));
}

const inviteText={'luxury':'با سلیقه‌ای از جنس آرامش، به دنیای عطرها و طعم‌های منتخب چایسا دعوتی. امیدواریم این همراهی برایت دل‌نشین و به‌یادماندنی باشد.','friendly':'گفتیم یک گوشه دنج از دنیای چایسا را با تو قسمت کنیم. بیا تا از عطر چای و طعم لحظه‌های خوب، کنار هم لذت ببریم.','art':'گاهی یک عطر، پنجره‌ای به خاطره‌ای دور است؛ و گاهی یک فنجان، آغاز یک روایت تازه. به روایت چایسا خوش آمدی.','religious':'امیدواریم روزگارت سرشار از آرامش، تندرستی و برکت باشد. خوشحالیم که می‌توانیم گوشه‌ای از لحظه‌های خوبت را با چایسا همراه شویم.','mystic':'در میان شتاب روزگار، گاهی یک مکث کوتاه کافی‌ست؛ یک عطر، یک فنجان، و بازگشت به روشنایی درون. به خلوت دل‌نشین چایسا دعوتی.','humor':'ورود به چایسا ممکن است باعث لبخند، انتخاب‌های خوشمزه و دلتنگی برای یک فنجان دیگر شود! مسئولیت این اتفاقات با خودت؛ ما فقط دعوتت کردیم.'};
const inviteLabels={'luxury':'لوکس و رسمی','friendly':'صمیمی و دوستانه','art':'هنری و شاعرانه','religious':'مذهبی و معنوی','mystic':'عارفانه و تأمل‌برانگیز','humor':'طنز و شوخ‌طبعانه'};
class InvitePage extends StatefulWidget{const InvitePage({super.key});@override State<InvitePage> createState()=>_InviteState();}
class _InviteState extends State<InvitePage>{final name=TextEditingController(),family=TextEditingController(),title=TextEditingController();String style='luxury',link='',message='';@override void dispose(){name.dispose();family.dispose();title.dispose();super.dispose();}void make(){if(name.text.trim().isEmpty)return;final params={'name':name.text.trim(),'style':style};if(family.text.trim().isNotEmpty)params['surname']=family.text.trim();if(title.text.trim().isNotEmpty)params['title']=title.text.trim();link=Uri.parse('${site}invitation.html').replace(queryParameters:params).toString();final full=[name.text.trim(),family.text.trim()].where((x)=>x.isNotEmpty).join(' ');final greeting=title.text.trim().isEmpty?full:'$full، ${title.text.trim()}';message='سلام $greeting 🌿\n\n${inviteText[style]}\n\nخوشحال می‌شویم مهمان دنیای چایسا باشی:\n$link\n\nبا مهر، چایسا';setState((){});}@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('ساخت دعوت‌نامه اختصاصی')),body:ListView(padding:const EdgeInsets.all(18),children:[const Text('برای هر دوست، یک دعوت با نام و حال‌وهوای دلخواهت بساز. بدون نیاز به ربات یا تنظیمات اضافی.',style:TextStyle(height:1.9)),TextField(controller:name,decoration:const InputDecoration(labelText:'نام مخاطب *')),TextField(controller:family,decoration:const InputDecoration(labelText:'نام خانوادگی (اختیاری)')),TextField(controller:title,decoration:const InputDecoration(labelText:'خطاب دلخواه (اختیاری)')),const SizedBox(height:12),DropdownButtonFormField(value:style,items:inviteLabels.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value))).toList(),onChanged:(v)=>setState(()=>style=v??'luxury')),const SizedBox(height:12),FilledButton(onPressed:make,child:const Text('ساخت دعوت‌نامه')),if(link.isNotEmpty)...[const Text('لینک اختصاصی مخاطب'),SelectableText(link),OutlinedButton(onPressed:()=>Clipboard.setData(ClipboardData(text:link)),child:const Text('کپی لینک')),const Text('متن آماده برای ارسال'),SelectableText(message),FilledButton(onPressed:()=>Clipboard.setData(ClipboardData(text:message)),child:const Text('کپی متن کامل دعوت‌نامه')),OutlinedButton(onPressed:()=>openUrl('https://t.me/share/url?url=${Uri.encodeComponent(link)}&text=${Uri.encodeComponent(message)}'),child:const Text('ارسال از طریق تلگرام')),const Text('اطلاعات حساس را در لینک دعوت‌نامه وارد نکن.',style:TextStyle(fontSize:11,color:muted))]])));}

class ExitPage extends StatelessWidget{const ExitPage({super.key});@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(backgroundColor:forest,body:Center(child:Container(margin:const EdgeInsets.all(22),padding:const EdgeInsets.all(28),decoration:BoxDecoration(border:Border.all(color:gold),borderRadius:BorderRadius.circular(25)),child:Column(mainAxisSize:MainAxisSize.min,children:[Image.asset('assets/chaysa_logo.png',height:70),const SizedBox(height:20),const Text('فعلاً خداحافظ 😢',style:TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.bold)),const Text('... ولی قول بده زود برگردی 🙏',style:TextStyle(color:Color(0xFFF0D99E),fontSize:19)),const SizedBox(height:20),OutlinedButton(onPressed:()=>SystemNavigator.pop(),style:OutlinedButton.styleFrom(foregroundColor:gold,side:const BorderSide(color:gold)),child:const Text('خدا نگهدارت باشه'))])))));}
).hasMatch(digits)?null:'کد پستی باید دقیقاً ۱۰ رقم باشد.';}
 String? _validateMessenger(String? value){
  final id=(value??'').trim();
  if(messenger=='telegram'&&!RegExp(r'^-?\\d{5,20}$').hasMatch(id))return 'شناسه عددی گفت‌وگوی تلگرام را وارد کنید.';
  if(messenger=='rubika'&&!RegExp(r'^[A-Za-z0-9_-]{12,80}$').hasMatch(id))return 'شناسه دریافتی از ربات روبیکا را وارد کنید.';
  return messenger.isEmpty?'پیام‌رسان را انتخاب کنید.':null;
 }
 Future<void> submit()async{
  if(busy||registered)return;
  if(!formKey.currentState!.validate())return;
  if(!accepted){setState(()=>status='برای ثبت سفارش، تأیید صحت اطلاعات الزامی است.');return;}
  setState((){busy=true;status='در حال ثبت سفارش...';});
  final customer=<String,String>{
   'name':name.text.trim(),'family':family.text.trim(),'contact':contact.text.trim(),
   'messengerPlatform':messenger,'messengerId':messengerId.text.trim(),
   'province':province.text.trim(),'city':city.text.trim(),'address':address.text.trim(),
   'postal':normalizeOrderDigits(postal.text).replaceAll(RegExp(r'[^0-9]'),''),
   'notes':notes.text.trim().isEmpty?'ندارد':notes.text.trim(),
  };
  final payload=buildOrderPayload(customer:customer,cart:widget.cart,termsAcceptedAt:DateTime.now().toUtc().toIso8601String());
  final client=HttpClient()..connectionTimeout=const Duration(seconds:8);
  try{
   final request=await client.postUrl(Uri.parse('${site}api/orders')).timeout(const Duration(seconds:12));
   request.headers.contentType=ContentType.json;request.headers.set(HttpHeaders.acceptHeader,'application/json');
   request.write(jsonEncode(payload));
   final response=await request.close().timeout(const Duration(seconds:20));
   final textBody=await response.transform(utf8.decoder).join();
   dynamic decoded;try{decoded=jsonDecode(textBody);}catch(_){decoded=null;}
   if(decoded is! Map||response.statusCode<200||response.statusCode>=300||decoded['ok']!=true)throw Exception(decoded is Map?(decoded['error']?.toString()??'ثبت سفارش انجام نشد.'):'پاسخ معتبر از سرور دریافت نشد.');
   final orderId=(decoded['orderId']??'').toString();
   if(orderId.isEmpty)throw Exception('پاسخ سرور شناسه سفارش ندارد؛ پیش از تلاش مجدد با پشتیبانی چایسا هماهنگ کنید.');
   final invoiceText=(decoded['invoice']??'').toString();
   final notificationOk=decoded['notificationStatus']=='sent'&&decoded['notificationStatusSaved']==true;
   final customerOk=decoded['customerDeliveryStatus']=='sent';
   final delivery=customerOk?'فاکتور به پیام‌رسان انتخابی شما ارسال شد.':'ارسال فاکتور به پیام‌رسان انتخابی تأیید نشد؛ شناسه سفارش را نگه دارید.';
   final admin=notificationOk?'اعلان سفارش به هر دو گیرنده ارسال شد.':'سفارش ثبت شده، اما ارسال پیش‌فاکتور برای مدیران کامل تأیید نشده است.';
   if(!mounted)return;
   setState((){registered=true;busy=false;invoice=invoiceText;status='سفارش با شناسه $orderId ثبت شد. $admin $delivery سفارش را دوباره ثبت نکنید.';});
   widget.onOrderRegistered();
  }catch(error){
   if(mounted)setState((){busy=false;status='نتیجه ثبت سفارش قطعی نیست: ${error.toString().replaceFirst('Exception: ','')} اگر پاسخ سرور قطع شده باشد، ممکن است سفارش ثبت شده باشد؛ پیش از ارسال دوباره با پشتیبانی چایسا هماهنگ کنید.';});
  }finally{client.close(force:true);if(mounted&&busy)setState(()=>busy=false);}
 }
 Widget _field(TextEditingController controller,String label,{String? Function(String?)? validator,int maxLines=1,TextInputType? keyboardType,String? hint})=>Padding(padding:const EdgeInsets.only(bottom:10),child:TextFormField(controller:controller,validator:validator??_required,maxLines:maxLines,keyboardType:keyboardType,decoration:InputDecoration(labelText:label,hintText:hint,alignLabelWithHint:maxLines>1)));
 @override Widget build(BuildContext context)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('اطلاعات و ثبت سفارش')),body:Form(key:formKey,child:ListView(padding:const EdgeInsets.all(18),children:[
  const Text('اطلاعات زیر برای ثبت سفارش و هماهنگی تحویل لازم است. قیمت نهایی در سرور چایسا محاسبه می‌شود و پس از ثبت، فاکتور و شناسه سفارش صادر خواهد شد.',style:TextStyle(height:1.9)),
  const SizedBox(height:14),_field(name,'نام *'),_field(family,'نام خانوادگی *'),_field(contact,'شماره تماس *',keyboardType:TextInputType.phone),
  DropdownButtonFormField<String>(initialValue:messenger.isEmpty?null:messenger,decoration:const InputDecoration(labelText:'پیام‌رسان انتخابی *'),items:const [DropdownMenuItem(value:'telegram',child:Text('تلگرام')),DropdownMenuItem(value:'rubika',child:Text('روبیکا'))],onChanged:registered?null:(v)=>setState(()=>messenger=v??''),validator:(_)=>messenger.isEmpty?'پیام‌رسان را انتخاب کنید.':null),
  const SizedBox(height:10),_field(messengerId,'شناسه گفت‌وگو در پیام‌رسان *',validator:_validateMessenger,hint:messenger=='telegram'?'شناسه عددی تلگرام':messenger=='rubika'?'شناسه دریافتی از ربات روبیکا':'ابتدا پیام‌رسان را انتخاب کنید'),
  if(messenger=='rubika')const Padding(padding:EdgeInsets.only(bottom:10),child:Text('ربات چایسا را باز کنید و Start را بزنید؛ شناسه گفت‌وگو را از ربات دریافت و اینجا وارد کنید.',style:TextStyle(fontSize:12,color:muted))),
  _field(province,'استان *'),_field(city,'شهر *'),_field(address,'نشانی دقیق محل تحویل *',maxLines:3),_field(postal,'کد پستی ۱۰ رقمی *',keyboardType:TextInputType.number,validator:_validatePostal),_field(notes,'توضیحات تحویل * (در صورت نداشتن، «ندارد» بنویسید)',maxLines:2),
  Card(color:const Color(0xFFFFFCF4),child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   const Text('خلاصه سفارش',style:TextStyle(fontWeight:FontWeight.bold,color:forest)),
   ...widget.cart.entries.map((e){final p=_product(e.key);return Padding(padding:const EdgeInsets.symmetric(vertical:4),child:Text('${p?.name??e.key} × ${fa('${e.value}')}'));}),
   const Divider(),Text('جمع تقریبی: ${estimatedTotal.toString().replaceAllMapped(RegExp(r'\\B(?=(\\d{3})+(?!\\d))'),(_)=>',')} تومان',style:const TextStyle(fontWeight:FontWeight.bold)),
   const Text('این مبلغ قطعی نیست؛ قیمت و جمع نهایی را سرور هنگام ثبت سفارش محاسبه می‌کند.',style:TextStyle(fontSize:11,color:muted)),
  ]))),
  CheckboxListTile(value:accepted,onChanged:registered?null:(v)=>setState(()=>accepted=v??false),controlAffinity:ListTileControlAffinity.leading,title:const Text('تمام اطلاعات واردشده، از جمله نام، شماره تماس، شناسه پیام‌رسان، استان، شهر، نشانی و کد پستی را بررسی و تأیید می‌کنم. مسئولیت صحت اطلاعات بر عهده من است.',style:TextStyle(fontSize:12,height:1.7)),contentPadding:EdgeInsets.zero),
  const Text('اطلاعات برای ثبت سفارش، هماهنگی تحویل و ارسال فاکتور به پیام‌رسان انتخابی به سامانه چایسا منتقل می‌شود.',style:TextStyle(fontSize:11,color:muted,height:1.7)),
  const SizedBox(height:12),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:busy||registered?null:submit,icon:Icon(registered?Icons.check:Icons.send),label:Text(busy?'در حال ثبت...':registered?'سفارش ثبت شد':'تأیید و ارسال سفارش'))),
  if(status.isNotEmpty)Padding(padding:const EdgeInsets.only(top:12),child:Text(status,style:TextStyle(color:registered?forest:Colors.deepOrange,height:1.8,fontWeight:FontWeight.w600))),
  if(invoice.isNotEmpty)...[
   const SizedBox(height:12),const Text('فاکتور ثبت‌شده',style:TextStyle(fontWeight:FontWeight.bold,color:forest)),
   SelectableText(invoice,style:const TextStyle(height:1.7)),
   OutlinedButton.icon(onPressed:()=>Clipboard.setData(ClipboardData(text:invoice)),icon:const Icon(Icons.copy),label:const Text('کپی فاکتور')),
  ],
 ]))));
}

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
 String _compact(String value)=>value.toLowerCase().replaceAll(RegExp(r'[\\s\\u200c\\u200f\\u200e.,،!؟؛:_\\-]+'),'');
 String? _validate(){
  if(first.text.trim().isEmpty||last.text.trim().isEmpty)return 'تکمیل نام و نام خانوادگی الزامی است.';
  final id=telegram.text.trim().replaceFirst(RegExp(r'^@'),'');
  if(!RegExp(r'^[A-Za-z0-9_]{5,32}$').hasMatch(id))return 'لطفاً آیدی تلگرام را درست وارد کنید؛ فقط حروف انگلیسی، عدد و زیرخط مجاز است.';
  if(q.text.trim().isEmpty)return 'متن پرسش نمی‌تواند خالی باشد.';
  final raw=q.text.trim();
  final linkPattern=RegExp(r'(https?://|www\\.|t\\.me/|telegram\\.me/|bit\\.ly/|tinyurl\\.com/|[a-z0-9-]+\\.(com|net|org|ir|io|co)(/|\\b))',caseSensitive:false);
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
  final client=HttpClient()..connectionTimeout=const Duration(seconds:8);
  try{
   final request=await client.postUrl(Uri.parse(questionApi)).timeout(const Duration(seconds:12));
   request.headers.contentType=ContentType.json;
   request.headers.set(HttpHeaders.acceptHeader,'application/json');
   request.write(jsonEncode(buildQuestionPayload(
    firstName:first.text,
    lastName:last.text,
    question:q.text,
    telegramUsername:telegram.text,
   )));
   final response=await request.close().timeout(const Duration(seconds:15));
   final responseText=await response.transform(utf8.decoder).join();
   final body=jsonDecode(responseText);
   if(response.statusCode<200||response.statusCode>=300||body is! Map||body['ok']!=true)throw Exception();
   if(!mounted)return;
   setState((){status='پرسشت با موفقیت ثبت شد. همکاران چایسا از طریق تلگرام پاسخ می‌دن.';q.clear();telegram.clear();});
  }catch(_){
   if(mounted)setState(()=>status='ارسال ناموفق بود؛ اتصال اینترنت را بررسی کن و دوباره تلاش کن.');
  }finally{
   client.close(force:true);
   if(mounted)setState(()=>busy=false);
  }
 }
 @override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('پرسش از شما، پاسخ از ما')),body:ListView(padding:const EdgeInsets.all(18),children:[
  const Text('سؤال، ابهام یا پیشنهادت رو برامون بنویس. همکاران چایسا بررسی می‌کنن و پاسخ رو در تلگرام می‌فرستن.',style:TextStyle(height:1.9)),
  const SizedBox(height:15),TextField(controller:first,decoration:const InputDecoration(labelText:'نام *')),const SizedBox(height:10),TextField(controller:last,decoration:const InputDecoration(labelText:'نام خانوادگی *')),
  const SizedBox(height:10),Row(children:[Container(padding:const EdgeInsets.symmetric(horizontal:16,vertical:17),decoration:BoxDecoration(color:const Color(0xFFEFECE4),borderRadius:BorderRadius.circular(12)),child:const Text('@',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold,color:forest))),const SizedBox(width:8),Expanded(child:TextField(controller:telegram,decoration:const InputDecoration(labelText:'آیدی تلگرام *',hintText:'username',helperText:'بدون علامت @ وارد کن')))]),
  const SizedBox(height:12),TextField(controller:q,maxLength:2000,maxLines:4,decoration:const InputDecoration(labelText:'متن پرسش *',alignLabelWithHint:true)),
  const SizedBox(height:10),const Text('ارسال لینک و محتوای توهین‌آمیز مجاز نیست. اطلاعات شما فقط برای پاسخ‌گویی به همین درخواست استفاده می‌شه.',style:TextStyle(fontSize:12,color:muted,height:1.8)),
  const SizedBox(height:12),FilledButton(onPressed:busy?null:send,child:Text(busy?'در حال ارسال...':'ارسال پرسش')),
  if(status.isNotEmpty)Padding(padding:const EdgeInsets.only(top:10),child:Text(status,textAlign:TextAlign.center,style:const TextStyle(height:1.8)))
 ])));
}

const inviteText={'luxury':'با سلیقه‌ای از جنس آرامش، به دنیای عطرها و طعم‌های منتخب چایسا دعوتی. امیدواریم این همراهی برایت دل‌نشین و به‌یادماندنی باشد.','friendly':'گفتیم یک گوشه دنج از دنیای چایسا را با تو قسمت کنیم. بیا تا از عطر چای و طعم لحظه‌های خوب، کنار هم لذت ببریم.','art':'گاهی یک عطر، پنجره‌ای به خاطره‌ای دور است؛ و گاهی یک فنجان، آغاز یک روایت تازه. به روایت چایسا خوش آمدی.','religious':'امیدواریم روزگارت سرشار از آرامش، تندرستی و برکت باشد. خوشحالیم که می‌توانیم گوشه‌ای از لحظه‌های خوبت را با چایسا همراه شویم.','mystic':'در میان شتاب روزگار، گاهی یک مکث کوتاه کافی‌ست؛ یک عطر، یک فنجان، و بازگشت به روشنایی درون. به خلوت دل‌نشین چایسا دعوتی.','humor':'ورود به چایسا ممکن است باعث لبخند، انتخاب‌های خوشمزه و دلتنگی برای یک فنجان دیگر شود! مسئولیت این اتفاقات با خودت؛ ما فقط دعوتت کردیم.'};
const inviteLabels={'luxury':'لوکس و رسمی','friendly':'صمیمی و دوستانه','art':'هنری و شاعرانه','religious':'مذهبی و معنوی','mystic':'عارفانه و تأمل‌برانگیز','humor':'طنز و شوخ‌طبعانه'};
class InvitePage extends StatefulWidget{const InvitePage({super.key});@override State<InvitePage> createState()=>_InviteState();}
class _InviteState extends State<InvitePage>{final name=TextEditingController(),family=TextEditingController(),title=TextEditingController();String style='luxury',link='',message='';@override void dispose(){name.dispose();family.dispose();title.dispose();super.dispose();}void make(){if(name.text.trim().isEmpty)return;final params={'name':name.text.trim(),'style':style};if(family.text.trim().isNotEmpty)params['surname']=family.text.trim();if(title.text.trim().isNotEmpty)params['title']=title.text.trim();link=Uri.parse('${site}invitation.html').replace(queryParameters:params).toString();final full=[name.text.trim(),family.text.trim()].where((x)=>x.isNotEmpty).join(' ');final greeting=title.text.trim().isEmpty?full:'$full، ${title.text.trim()}';message='سلام $greeting 🌿\n\n${inviteText[style]}\n\nخوشحال می‌شویم مهمان دنیای چایسا باشی:\n$link\n\nبا مهر، چایسا';setState((){});}@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('ساخت دعوت‌نامه اختصاصی')),body:ListView(padding:const EdgeInsets.all(18),children:[const Text('برای هر دوست، یک دعوت با نام و حال‌وهوای دلخواهت بساز. بدون نیاز به ربات یا تنظیمات اضافی.',style:TextStyle(height:1.9)),TextField(controller:name,decoration:const InputDecoration(labelText:'نام مخاطب *')),TextField(controller:family,decoration:const InputDecoration(labelText:'نام خانوادگی (اختیاری)')),TextField(controller:title,decoration:const InputDecoration(labelText:'خطاب دلخواه (اختیاری)')),const SizedBox(height:12),DropdownButtonFormField(value:style,items:inviteLabels.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value))).toList(),onChanged:(v)=>setState(()=>style=v??'luxury')),const SizedBox(height:12),FilledButton(onPressed:make,child:const Text('ساخت دعوت‌نامه')),if(link.isNotEmpty)...[const Text('لینک اختصاصی مخاطب'),SelectableText(link),OutlinedButton(onPressed:()=>Clipboard.setData(ClipboardData(text:link)),child:const Text('کپی لینک')),const Text('متن آماده برای ارسال'),SelectableText(message),FilledButton(onPressed:()=>Clipboard.setData(ClipboardData(text:message)),child:const Text('کپی متن کامل دعوت‌نامه')),OutlinedButton(onPressed:()=>openUrl('https://t.me/share/url?url=${Uri.encodeComponent(link)}&text=${Uri.encodeComponent(message)}'),child:const Text('ارسال از طریق تلگرام')),const Text('اطلاعات حساس را در لینک دعوت‌نامه وارد نکن.',style:TextStyle(fontSize:11,color:muted))]])));}

class ExitPage extends StatelessWidget{const ExitPage({super.key});@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(backgroundColor:forest,body:Center(child:Container(margin:const EdgeInsets.all(22),padding:const EdgeInsets.all(28),decoration:BoxDecoration(border:Border.all(color:gold),borderRadius:BorderRadius.circular(25)),child:Column(mainAxisSize:MainAxisSize.min,children:[Image.asset('assets/chaysa_logo.png',height:70),const SizedBox(height:20),const Text('فعلاً خداحافظ 😢',style:TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.bold)),const Text('... ولی قول بده زود برگردی 🙏',style:TextStyle(color:Color(0xFFF0D99E),fontSize:19)),const SizedBox(height:20),OutlinedButton(onPressed:()=>SystemNavigator.pop(),style:OutlinedButton.styleFrom(foregroundColor:gold,side:const BorderSide(color:gold)),child:const Text('خدا نگهدارت باشه'))])))));}
).hasMatch(id))return 'شناسه عددی گفت‌وگوی تلگرام را وارد کنید.';
  if(messenger=='rubika'&&!RegExp(r'^[A-Za-z0-9_-]{12,80}$').hasMatch(id))return 'شناسه دریافتی از ربات روبیکا را وارد کنید.';
  return messenger.isEmpty?'پیام‌رسان را انتخاب کنید.':null;
 }
 Future<void> submit()async{
  if(busy||registered)return;
  if(!formKey.currentState!.validate())return;
  if(!accepted){setState(()=>status='برای ثبت سفارش، تأیید صحت اطلاعات الزامی است.');return;}
  setState((){busy=true;status='در حال ثبت سفارش...';});
  final customer=<String,String>{
   'name':name.text.trim(),'family':family.text.trim(),'contact':contact.text.trim(),
   'messengerPlatform':messenger,'messengerId':messengerId.text.trim(),
   'province':province.text.trim(),'city':city.text.trim(),'address':address.text.trim(),
   'postal':normalizeOrderDigits(postal.text).replaceAll(RegExp(r'[^0-9]'),''),
   'notes':notes.text.trim().isEmpty?'ندارد':notes.text.trim(),
  };
  final payload=buildOrderPayload(customer:customer,cart:widget.cart,termsAcceptedAt:DateTime.now().toUtc().toIso8601String());
  final client=HttpClient()..connectionTimeout=const Duration(seconds:8);
  try{
   final request=await client.postUrl(Uri.parse('${site}api/orders')).timeout(const Duration(seconds:12));
   request.headers.contentType=ContentType.json;request.headers.set(HttpHeaders.acceptHeader,'application/json');
   request.write(jsonEncode(payload));
   final response=await request.close().timeout(const Duration(seconds:20));
   final textBody=await response.transform(utf8.decoder).join();
   dynamic decoded;try{decoded=jsonDecode(textBody);}catch(_){decoded=null;}
   if(decoded is! Map||response.statusCode<200||response.statusCode>=300||decoded['ok']!=true)throw Exception(decoded is Map?(decoded['error']?.toString()??'ثبت سفارش انجام نشد.'):'پاسخ معتبر از سرور دریافت نشد.');
   final orderId=(decoded['orderId']??'').toString();
   if(orderId.isEmpty)throw Exception('پاسخ سرور شناسه سفارش ندارد؛ پیش از تلاش مجدد با پشتیبانی چایسا هماهنگ کنید.');
   final invoiceText=(decoded['invoice']??'').toString();
   final notificationOk=decoded['notificationStatus']=='sent'&&decoded['notificationStatusSaved']==true;
   final customerOk=decoded['customerDeliveryStatus']=='sent';
   final delivery=customerOk?'فاکتور به پیام‌رسان انتخابی شما ارسال شد.':'ارسال فاکتور به پیام‌رسان انتخابی تأیید نشد؛ شناسه سفارش را نگه دارید.';
   final admin=notificationOk?'اعلان سفارش به هر دو گیرنده ارسال شد.':'سفارش ثبت شده، اما ارسال پیش‌فاکتور برای مدیران کامل تأیید نشده است.';
   if(!mounted)return;
   setState((){registered=true;busy=false;invoice=invoiceText;status='سفارش با شناسه $orderId ثبت شد. $admin $delivery سفارش را دوباره ثبت نکنید.';});
   widget.onOrderRegistered();
  }catch(error){
   if(mounted)setState((){busy=false;status='نتیجه ثبت سفارش قطعی نیست: ${error.toString().replaceFirst('Exception: ','')} اگر پاسخ سرور قطع شده باشد، ممکن است سفارش ثبت شده باشد؛ پیش از ارسال دوباره با پشتیبانی چایسا هماهنگ کنید.';});
  }finally{client.close(force:true);if(mounted&&busy)setState(()=>busy=false);}
 }
 Widget _field(TextEditingController controller,String label,{String? Function(String?)? validator,int maxLines=1,TextInputType? keyboardType,String? hint})=>Padding(padding:const EdgeInsets.only(bottom:10),child:TextFormField(controller:controller,validator:validator??_required,maxLines:maxLines,keyboardType:keyboardType,decoration:InputDecoration(labelText:label,hintText:hint,alignLabelWithHint:maxLines>1)));
 @override Widget build(BuildContext context)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('اطلاعات و ثبت سفارش')),body:Form(key:formKey,child:ListView(padding:const EdgeInsets.all(18),children:[
  const Text('اطلاعات زیر برای ثبت سفارش و هماهنگی تحویل لازم است. قیمت نهایی در سرور چایسا محاسبه می‌شود و پس از ثبت، فاکتور و شناسه سفارش صادر خواهد شد.',style:TextStyle(height:1.9)),
  const SizedBox(height:14),_field(name,'نام *'),_field(family,'نام خانوادگی *'),_field(contact,'شماره تماس *',keyboardType:TextInputType.phone),
  DropdownButtonFormField<String>(initialValue:messenger.isEmpty?null:messenger,decoration:const InputDecoration(labelText:'پیام‌رسان انتخابی *'),items:const [DropdownMenuItem(value:'telegram',child:Text('تلگرام')),DropdownMenuItem(value:'rubika',child:Text('روبیکا'))],onChanged:registered?null:(v)=>setState(()=>messenger=v??''),validator:(_)=>messenger.isEmpty?'پیام‌رسان را انتخاب کنید.':null),
  const SizedBox(height:10),_field(messengerId,'شناسه گفت‌وگو در پیام‌رسان *',validator:_validateMessenger,hint:messenger=='telegram'?'شناسه عددی تلگرام':messenger=='rubika'?'شناسه دریافتی از ربات روبیکا':'ابتدا پیام‌رسان را انتخاب کنید'),
  if(messenger=='rubika')const Padding(padding:EdgeInsets.only(bottom:10),child:Text('ربات چایسا را باز کنید و Start را بزنید؛ شناسه گفت‌وگو را از ربات دریافت و اینجا وارد کنید.',style:TextStyle(fontSize:12,color:muted))),
  _field(province,'استان *'),_field(city,'شهر *'),_field(address,'نشانی دقیق محل تحویل *',maxLines:3),_field(postal,'کد پستی ۱۰ رقمی *',keyboardType:TextInputType.number,validator:_validatePostal),_field(notes,'توضیحات تحویل * (در صورت نداشتن، «ندارد» بنویسید)',maxLines:2),
  Card(color:const Color(0xFFFFFCF4),child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   const Text('خلاصه سفارش',style:TextStyle(fontWeight:FontWeight.bold,color:forest)),
   ...widget.cart.entries.map((e){final p=_product(e.key);return Padding(padding:const EdgeInsets.symmetric(vertical:4),child:Text('${p?.name??e.key} × ${fa('${e.value}')}'));}),
   const Divider(),Text('جمع تقریبی: ${estimatedTotal.toString().replaceAllMapped(RegExp(r'\\B(?=(\\d{3})+(?!\\d))'),(_)=>',')} تومان',style:const TextStyle(fontWeight:FontWeight.bold)),
   const Text('این مبلغ قطعی نیست؛ قیمت و جمع نهایی را سرور هنگام ثبت سفارش محاسبه می‌کند.',style:TextStyle(fontSize:11,color:muted)),
  ]))),
  CheckboxListTile(value:accepted,onChanged:registered?null:(v)=>setState(()=>accepted=v??false),controlAffinity:ListTileControlAffinity.leading,title:const Text('تمام اطلاعات واردشده، از جمله نام، شماره تماس، شناسه پیام‌رسان، استان، شهر، نشانی و کد پستی را بررسی و تأیید می‌کنم. مسئولیت صحت اطلاعات بر عهده من است.',style:TextStyle(fontSize:12,height:1.7)),contentPadding:EdgeInsets.zero),
  const Text('اطلاعات برای ثبت سفارش، هماهنگی تحویل و ارسال فاکتور به پیام‌رسان انتخابی به سامانه چایسا منتقل می‌شود.',style:TextStyle(fontSize:11,color:muted,height:1.7)),
  const SizedBox(height:12),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:busy||registered?null:submit,icon:Icon(registered?Icons.check:Icons.send),label:Text(busy?'در حال ثبت...':registered?'سفارش ثبت شد':'تأیید و ارسال سفارش'))),
  if(status.isNotEmpty)Padding(padding:const EdgeInsets.only(top:12),child:Text(status,style:TextStyle(color:registered?forest:Colors.deepOrange,height:1.8,fontWeight:FontWeight.w600))),
  if(invoice.isNotEmpty)...[
   const SizedBox(height:12),const Text('فاکتور ثبت‌شده',style:TextStyle(fontWeight:FontWeight.bold,color:forest)),
   SelectableText(invoice,style:const TextStyle(height:1.7)),
   OutlinedButton.icon(onPressed:()=>Clipboard.setData(ClipboardData(text:invoice)),icon:const Icon(Icons.copy),label:const Text('کپی فاکتور')),
  ],
 ]))));
}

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
 String _compact(String value)=>value.toLowerCase().replaceAll(RegExp(r'[\\s\\u200c\\u200f\\u200e.,،!؟؛:_\\-]+'),'');
 String? _validate(){
  if(first.text.trim().isEmpty||last.text.trim().isEmpty)return 'تکمیل نام و نام خانوادگی الزامی است.';
  final id=telegram.text.trim().replaceFirst(RegExp(r'^@'),'');
  if(!RegExp(r'^[A-Za-z0-9_]{5,32}$').hasMatch(id))return 'لطفاً آیدی تلگرام را درست وارد کنید؛ فقط حروف انگلیسی، عدد و زیرخط مجاز است.';
  if(q.text.trim().isEmpty)return 'متن پرسش نمی‌تواند خالی باشد.';
  final raw=q.text.trim();
  final linkPattern=RegExp(r'(https?://|www\\.|t\\.me/|telegram\\.me/|bit\\.ly/|tinyurl\\.com/|[a-z0-9-]+\\.(com|net|org|ir|io|co)(/|\\b))',caseSensitive:false);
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
  final client=HttpClient()..connectionTimeout=const Duration(seconds:8);
  try{
   final request=await client.postUrl(Uri.parse(questionApi)).timeout(const Duration(seconds:12));
   request.headers.contentType=ContentType.json;
   request.headers.set(HttpHeaders.acceptHeader,'application/json');
   request.write(jsonEncode(buildQuestionPayload(
    firstName:first.text,
    lastName:last.text,
    question:q.text,
    telegramUsername:telegram.text,
   )));
   final response=await request.close().timeout(const Duration(seconds:15));
   final responseText=await response.transform(utf8.decoder).join();
   final body=jsonDecode(responseText);
   if(response.statusCode<200||response.statusCode>=300||body is! Map||body['ok']!=true)throw Exception();
   if(!mounted)return;
   setState((){status='پرسشت با موفقیت ثبت شد. همکاران چایسا از طریق تلگرام پاسخ می‌دن.';q.clear();telegram.clear();});
  }catch(_){
   if(mounted)setState(()=>status='ارسال ناموفق بود؛ اتصال اینترنت را بررسی کن و دوباره تلاش کن.');
  }finally{
   client.close(force:true);
   if(mounted)setState(()=>busy=false);
  }
 }
 @override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('پرسش از شما، پاسخ از ما')),body:ListView(padding:const EdgeInsets.all(18),children:[
  const Text('سؤال، ابهام یا پیشنهادت رو برامون بنویس. همکاران چایسا بررسی می‌کنن و پاسخ رو در تلگرام می‌فرستن.',style:TextStyle(height:1.9)),
  const SizedBox(height:15),TextField(controller:first,decoration:const InputDecoration(labelText:'نام *')),const SizedBox(height:10),TextField(controller:last,decoration:const InputDecoration(labelText:'نام خانوادگی *')),
  const SizedBox(height:10),Row(children:[Container(padding:const EdgeInsets.symmetric(horizontal:16,vertical:17),decoration:BoxDecoration(color:const Color(0xFFEFECE4),borderRadius:BorderRadius.circular(12)),child:const Text('@',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold,color:forest))),const SizedBox(width:8),Expanded(child:TextField(controller:telegram,decoration:const InputDecoration(labelText:'آیدی تلگرام *',hintText:'username',helperText:'بدون علامت @ وارد کن')))]),
  const SizedBox(height:12),TextField(controller:q,maxLength:2000,maxLines:4,decoration:const InputDecoration(labelText:'متن پرسش *',alignLabelWithHint:true)),
  const SizedBox(height:10),const Text('ارسال لینک و محتوای توهین‌آمیز مجاز نیست. اطلاعات شما فقط برای پاسخ‌گویی به همین درخواست استفاده می‌شه.',style:TextStyle(fontSize:12,color:muted,height:1.8)),
  const SizedBox(height:12),FilledButton(onPressed:busy?null:send,child:Text(busy?'در حال ارسال...':'ارسال پرسش')),
  if(status.isNotEmpty)Padding(padding:const EdgeInsets.only(top:10),child:Text(status,textAlign:TextAlign.center,style:const TextStyle(height:1.8)))
 ])));
}

const inviteText={'luxury':'با سلیقه‌ای از جنس آرامش، به دنیای عطرها و طعم‌های منتخب چایسا دعوتی. امیدواریم این همراهی برایت دل‌نشین و به‌یادماندنی باشد.','friendly':'گفتیم یک گوشه دنج از دنیای چایسا را با تو قسمت کنیم. بیا تا از عطر چای و طعم لحظه‌های خوب، کنار هم لذت ببریم.','art':'گاهی یک عطر، پنجره‌ای به خاطره‌ای دور است؛ و گاهی یک فنجان، آغاز یک روایت تازه. به روایت چایسا خوش آمدی.','religious':'امیدواریم روزگارت سرشار از آرامش، تندرستی و برکت باشد. خوشحالیم که می‌توانیم گوشه‌ای از لحظه‌های خوبت را با چایسا همراه شویم.','mystic':'در میان شتاب روزگار، گاهی یک مکث کوتاه کافی‌ست؛ یک عطر، یک فنجان، و بازگشت به روشنایی درون. به خلوت دل‌نشین چایسا دعوتی.','humor':'ورود به چایسا ممکن است باعث لبخند، انتخاب‌های خوشمزه و دلتنگی برای یک فنجان دیگر شود! مسئولیت این اتفاقات با خودت؛ ما فقط دعوتت کردیم.'};
const inviteLabels={'luxury':'لوکس و رسمی','friendly':'صمیمی و دوستانه','art':'هنری و شاعرانه','religious':'مذهبی و معنوی','mystic':'عارفانه و تأمل‌برانگیز','humor':'طنز و شوخ‌طبعانه'};
class InvitePage extends StatefulWidget{const InvitePage({super.key});@override State<InvitePage> createState()=>_InviteState();}
class _InviteState extends State<InvitePage>{final name=TextEditingController(),family=TextEditingController(),title=TextEditingController();String style='luxury',link='',message='';@override void dispose(){name.dispose();family.dispose();title.dispose();super.dispose();}void make(){if(name.text.trim().isEmpty)return;final params={'name':name.text.trim(),'style':style};if(family.text.trim().isNotEmpty)params['surname']=family.text.trim();if(title.text.trim().isNotEmpty)params['title']=title.text.trim();link=Uri.parse('${site}invitation.html').replace(queryParameters:params).toString();final full=[name.text.trim(),family.text.trim()].where((x)=>x.isNotEmpty).join(' ');final greeting=title.text.trim().isEmpty?full:'$full، ${title.text.trim()}';message='سلام $greeting 🌿\n\n${inviteText[style]}\n\nخوشحال می‌شویم مهمان دنیای چایسا باشی:\n$link\n\nبا مهر، چایسا';setState((){});}@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('ساخت دعوت‌نامه اختصاصی')),body:ListView(padding:const EdgeInsets.all(18),children:[const Text('برای هر دوست، یک دعوت با نام و حال‌وهوای دلخواهت بساز. بدون نیاز به ربات یا تنظیمات اضافی.',style:TextStyle(height:1.9)),TextField(controller:name,decoration:const InputDecoration(labelText:'نام مخاطب *')),TextField(controller:family,decoration:const InputDecoration(labelText:'نام خانوادگی (اختیاری)')),TextField(controller:title,decoration:const InputDecoration(labelText:'خطاب دلخواه (اختیاری)')),const SizedBox(height:12),DropdownButtonFormField(value:style,items:inviteLabels.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value))).toList(),onChanged:(v)=>setState(()=>style=v??'luxury')),const SizedBox(height:12),FilledButton(onPressed:make,child:const Text('ساخت دعوت‌نامه')),if(link.isNotEmpty)...[const Text('لینک اختصاصی مخاطب'),SelectableText(link),OutlinedButton(onPressed:()=>Clipboard.setData(ClipboardData(text:link)),child:const Text('کپی لینک')),const Text('متن آماده برای ارسال'),SelectableText(message),FilledButton(onPressed:()=>Clipboard.setData(ClipboardData(text:message)),child:const Text('کپی متن کامل دعوت‌نامه')),OutlinedButton(onPressed:()=>openUrl('https://t.me/share/url?url=${Uri.encodeComponent(link)}&text=${Uri.encodeComponent(message)}'),child:const Text('ارسال از طریق تلگرام')),const Text('اطلاعات حساس را در لینک دعوت‌نامه وارد نکن.',style:TextStyle(fontSize:11,color:muted))]])));}

class ExitPage extends StatelessWidget{const ExitPage({super.key});@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(backgroundColor:forest,body:Center(child:Container(margin:const EdgeInsets.all(22),padding:const EdgeInsets.all(28),decoration:BoxDecoration(border:Border.all(color:gold),borderRadius:BorderRadius.circular(25)),child:Column(mainAxisSize:MainAxisSize.min,children:[Image.asset('assets/chaysa_logo.png',height:70),const SizedBox(height:20),const Text('فعلاً خداحافظ 😢',style:TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.bold)),const Text('... ولی قول بده زود برگردی 🙏',style:TextStyle(color:Color(0xFFF0D99E),fontSize:19)),const SizedBox(height:20),OutlinedButton(onPressed:()=>SystemNavigator.pop(),style:OutlinedButton.styleFrom(foregroundColor:gold,side:const BorderSide(color:gold)),child:const Text('خدا نگهدارت باشه'))])))));}
).hasMatch(digits)?null:'کد پستی باید دقیقاً ۱۰ رقم باشد.';}
 String? _validateMessenger(String? value){
  final id=(value??'').trim();
  if(messenger=='telegram'&&!RegExp(r'^-?\d{5,20}).hasMatch(id))return 'شناسه عددی گفت‌وگوی تلگرام را وارد کنید.';
  if(messenger=='rubika'&&!RegExp(r'^[A-Za-z0-9_-]{12,80}$').hasMatch(id))return 'شناسه دریافتی از ربات روبیکا را وارد کنید.';
  return messenger.isEmpty?'پیام‌رسان را انتخاب کنید.':null;
 }
 Future<void> submit()async{
  if(busy||registered)return;
  if(!formKey.currentState!.validate())return;
  if(!accepted){setState(()=>status='برای ثبت سفارش، تأیید صحت اطلاعات الزامی است.');return;}
  setState((){busy=true;status='در حال ثبت سفارش...';});
  final customer=<String,String>{
   'name':name.text.trim(),'family':family.text.trim(),'contact':contact.text.trim(),
   'messengerPlatform':messenger,'messengerId':messengerId.text.trim(),
   'province':province.text.trim(),'city':city.text.trim(),'address':address.text.trim(),
   'postal':normalizeOrderDigits(postal.text).replaceAll(RegExp(r'[^0-9]'),''),
   'notes':notes.text.trim().isEmpty?'ندارد':notes.text.trim(),
  };
  final payload=buildOrderPayload(customer:customer,cart:widget.cart,termsAcceptedAt:DateTime.now().toUtc().toIso8601String());
  final client=HttpClient()..connectionTimeout=const Duration(seconds:8);
  try{
   final request=await client.postUrl(Uri.parse('${site}api/orders')).timeout(const Duration(seconds:12));
   request.headers.contentType=ContentType.json;request.headers.set(HttpHeaders.acceptHeader,'application/json');
   request.write(jsonEncode(payload));
   final response=await request.close().timeout(const Duration(seconds:20));
   final textBody=await response.transform(utf8.decoder).join();
   dynamic decoded;try{decoded=jsonDecode(textBody);}catch(_){decoded=null;}
   if(decoded is! Map||response.statusCode<200||response.statusCode>=300||decoded['ok']!=true)throw Exception(decoded is Map?(decoded['error']?.toString()??'ثبت سفارش انجام نشد.'):'پاسخ معتبر از سرور دریافت نشد.');
   final orderId=(decoded['orderId']??'').toString();
   if(orderId.isEmpty)throw Exception('پاسخ سرور شناسه سفارش ندارد؛ پیش از تلاش مجدد با پشتیبانی چایسا هماهنگ کنید.');
   final invoiceText=(decoded['invoice']??'').toString();
   final notificationOk=decoded['notificationStatus']=='sent'&&decoded['notificationStatusSaved']==true;
   final customerOk=decoded['customerDeliveryStatus']=='sent';
   final delivery=customerOk?'فاکتور به پیام‌رسان انتخابی شما ارسال شد.':'ارسال فاکتور به پیام‌رسان انتخابی تأیید نشد؛ شناسه سفارش را نگه دارید.';
   final admin=notificationOk?'اعلان سفارش به هر دو گیرنده ارسال شد.':'سفارش ثبت شده، اما ارسال پیش‌فاکتور برای مدیران کامل تأیید نشده است.';
   if(!mounted)return;
   setState((){registered=true;busy=false;invoice=invoiceText;status='سفارش با شناسه $orderId ثبت شد. $admin $delivery سفارش را دوباره ثبت نکنید.';});
   widget.onOrderRegistered();
  }catch(error){
   if(mounted)setState((){busy=false;status='نتیجه ثبت سفارش قطعی نیست: ${error.toString().replaceFirst('Exception: ','')} اگر پاسخ سرور قطع شده باشد، ممکن است سفارش ثبت شده باشد؛ پیش از ارسال دوباره با پشتیبانی چایسا هماهنگ کنید.';});
  }finally{client.close(force:true);if(mounted&&busy)setState(()=>busy=false);}
 }
 Widget _field(TextEditingController controller,String label,{String? Function(String?)? validator,int maxLines=1,TextInputType? keyboardType,String? hint})=>Padding(padding:const EdgeInsets.only(bottom:10),child:TextFormField(controller:controller,validator:validator??_required,maxLines:maxLines,keyboardType:keyboardType,decoration:InputDecoration(labelText:label,hintText:hint,alignLabelWithHint:maxLines>1)));
 @override Widget build(BuildContext context)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('اطلاعات و ثبت سفارش')),body:Form(key:formKey,child:ListView(padding:const EdgeInsets.all(18),children:[
  const Text('اطلاعات زیر برای ثبت سفارش و هماهنگی تحویل لازم است. قیمت نهایی در سرور چایسا محاسبه می‌شود و پس از ثبت، فاکتور و شناسه سفارش صادر خواهد شد.',style:TextStyle(height:1.9)),
  const SizedBox(height:14),_field(name,'نام *'),_field(family,'نام خانوادگی *'),_field(contact,'شماره تماس *',keyboardType:TextInputType.phone),
  DropdownButtonFormField<String>(initialValue:messenger.isEmpty?null:messenger,decoration:const InputDecoration(labelText:'پیام‌رسان انتخابی *'),items:const [DropdownMenuItem(value:'telegram',child:Text('تلگرام')),DropdownMenuItem(value:'rubika',child:Text('روبیکا'))],onChanged:registered?null:(v)=>setState(()=>messenger=v??''),validator:(_)=>messenger.isEmpty?'پیام‌رسان را انتخاب کنید.':null),
  const SizedBox(height:10),_field(messengerId,'شناسه گفت‌وگو در پیام‌رسان *',validator:_validateMessenger,hint:messenger=='telegram'?'شناسه عددی تلگرام':messenger=='rubika'?'شناسه دریافتی از ربات روبیکا':'ابتدا پیام‌رسان را انتخاب کنید'),
  if(messenger=='rubika')const Padding(padding:EdgeInsets.only(bottom:10),child:Text('ربات چایسا را باز کنید و Start را بزنید؛ شناسه گفت‌وگو را از ربات دریافت و اینجا وارد کنید.',style:TextStyle(fontSize:12,color:muted))),
  _field(province,'استان *'),_field(city,'شهر *'),_field(address,'نشانی دقیق محل تحویل *',maxLines:3),_field(postal,'کد پستی ۱۰ رقمی *',keyboardType:TextInputType.number,validator:_validatePostal),_field(notes,'توضیحات تحویل * (در صورت نداشتن، «ندارد» بنویسید)',maxLines:2),
  Card(color:const Color(0xFFFFFCF4),child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   const Text('خلاصه سفارش',style:TextStyle(fontWeight:FontWeight.bold,color:forest)),
   ...widget.cart.entries.map((e){final p=_product(e.key);return Padding(padding:const EdgeInsets.symmetric(vertical:4),child:Text('${p?.name??e.key} × ${fa('${e.value}')}'));}),
   const Divider(),Text('جمع تقریبی: ${estimatedTotal.toString().replaceAllMapped(RegExp(r'\\B(?=(\\d{3})+(?!\\d))'),(_)=>',')} تومان',style:const TextStyle(fontWeight:FontWeight.bold)),
   const Text('این مبلغ قطعی نیست؛ قیمت و جمع نهایی را سرور هنگام ثبت سفارش محاسبه می‌کند.',style:TextStyle(fontSize:11,color:muted)),
  ]))),
  CheckboxListTile(value:accepted,onChanged:registered?null:(v)=>setState(()=>accepted=v??false),controlAffinity:ListTileControlAffinity.leading,title:const Text('تمام اطلاعات واردشده، از جمله نام، شماره تماس، شناسه پیام‌رسان، استان، شهر، نشانی و کد پستی را بررسی و تأیید می‌کنم. مسئولیت صحت اطلاعات بر عهده من است.',style:TextStyle(fontSize:12,height:1.7)),contentPadding:EdgeInsets.zero),
  const Text('اطلاعات برای ثبت سفارش، هماهنگی تحویل و ارسال فاکتور به پیام‌رسان انتخابی به سامانه چایسا منتقل می‌شود.',style:TextStyle(fontSize:11,color:muted,height:1.7)),
  const SizedBox(height:12),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:busy||registered?null:submit,icon:Icon(registered?Icons.check:Icons.send),label:Text(busy?'در حال ثبت...':registered?'سفارش ثبت شد':'تأیید و ارسال سفارش'))),
  if(status.isNotEmpty)Padding(padding:const EdgeInsets.only(top:12),child:Text(status,style:TextStyle(color:registered?forest:Colors.deepOrange,height:1.8,fontWeight:FontWeight.w600))),
  if(invoice.isNotEmpty)...[
   const SizedBox(height:12),const Text('فاکتور ثبت‌شده',style:TextStyle(fontWeight:FontWeight.bold,color:forest)),
   SelectableText(invoice,style:const TextStyle(height:1.7)),
   OutlinedButton.icon(onPressed:()=>Clipboard.setData(ClipboardData(text:invoice)),icon:const Icon(Icons.copy),label:const Text('کپی فاکتور')),
  ],
 ]))));
}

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
 String _compact(String value)=>value.toLowerCase().replaceAll(RegExp(r'[\\s\\u200c\\u200f\\u200e.,،!؟؛:_\\-]+'),'');
 String? _validate(){
  if(first.text.trim().isEmpty||last.text.trim().isEmpty)return 'تکمیل نام و نام خانوادگی الزامی است.';
  final id=telegram.text.trim().replaceFirst(RegExp(r'^@'),'');
  if(!RegExp(r'^[A-Za-z0-9_]{5,32}$').hasMatch(id))return 'لطفاً آیدی تلگرام را درست وارد کنید؛ فقط حروف انگلیسی، عدد و زیرخط مجاز است.';
  if(q.text.trim().isEmpty)return 'متن پرسش نمی‌تواند خالی باشد.';
  final raw=q.text.trim();
  final linkPattern=RegExp(r'(https?://|www\\.|t\\.me/|telegram\\.me/|bit\\.ly/|tinyurl\\.com/|[a-z0-9-]+\\.(com|net|org|ir|io|co)(/|\\b))',caseSensitive:false);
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
  final client=HttpClient()..connectionTimeout=const Duration(seconds:8);
  try{
   final request=await client.postUrl(Uri.parse(questionApi)).timeout(const Duration(seconds:12));
   request.headers.contentType=ContentType.json;
   request.headers.set(HttpHeaders.acceptHeader,'application/json');
   request.write(jsonEncode(buildQuestionPayload(
    firstName:first.text,
    lastName:last.text,
    question:q.text,
    telegramUsername:telegram.text,
   )));
   final response=await request.close().timeout(const Duration(seconds:15));
   final responseText=await response.transform(utf8.decoder).join();
   final body=jsonDecode(responseText);
   if(response.statusCode<200||response.statusCode>=300||body is! Map||body['ok']!=true)throw Exception();
   if(!mounted)return;
   setState((){status='پرسشت با موفقیت ثبت شد. همکاران چایسا از طریق تلگرام پاسخ می‌دن.';q.clear();telegram.clear();});
  }catch(_){
   if(mounted)setState(()=>status='ارسال ناموفق بود؛ اتصال اینترنت را بررسی کن و دوباره تلاش کن.');
  }finally{
   client.close(force:true);
   if(mounted)setState(()=>busy=false);
  }
 }
 @override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('پرسش از شما، پاسخ از ما')),body:ListView(padding:const EdgeInsets.all(18),children:[
  const Text('سؤال، ابهام یا پیشنهادت رو برامون بنویس. همکاران چایسا بررسی می‌کنن و پاسخ رو در تلگرام می‌فرستن.',style:TextStyle(height:1.9)),
  const SizedBox(height:15),TextField(controller:first,decoration:const InputDecoration(labelText:'نام *')),const SizedBox(height:10),TextField(controller:last,decoration:const InputDecoration(labelText:'نام خانوادگی *')),
  const SizedBox(height:10),Row(children:[Container(padding:const EdgeInsets.symmetric(horizontal:16,vertical:17),decoration:BoxDecoration(color:const Color(0xFFEFECE4),borderRadius:BorderRadius.circular(12)),child:const Text('@',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold,color:forest))),const SizedBox(width:8),Expanded(child:TextField(controller:telegram,decoration:const InputDecoration(labelText:'آیدی تلگرام *',hintText:'username',helperText:'بدون علامت @ وارد کن')))]),
  const SizedBox(height:12),TextField(controller:q,maxLength:2000,maxLines:4,decoration:const InputDecoration(labelText:'متن پرسش *',alignLabelWithHint:true)),
  const SizedBox(height:10),const Text('ارسال لینک و محتوای توهین‌آمیز مجاز نیست. اطلاعات شما فقط برای پاسخ‌گویی به همین درخواست استفاده می‌شه.',style:TextStyle(fontSize:12,color:muted,height:1.8)),
  const SizedBox(height:12),FilledButton(onPressed:busy?null:send,child:Text(busy?'در حال ارسال...':'ارسال پرسش')),
  if(status.isNotEmpty)Padding(padding:const EdgeInsets.only(top:10),child:Text(status,textAlign:TextAlign.center,style:const TextStyle(height:1.8)))
 ])));
}

const inviteText={'luxury':'با سلیقه‌ای از جنس آرامش، به دنیای عطرها و طعم‌های منتخب چایسا دعوتی. امیدواریم این همراهی برایت دل‌نشین و به‌یادماندنی باشد.','friendly':'گفتیم یک گوشه دنج از دنیای چایسا را با تو قسمت کنیم. بیا تا از عطر چای و طعم لحظه‌های خوب، کنار هم لذت ببریم.','art':'گاهی یک عطر، پنجره‌ای به خاطره‌ای دور است؛ و گاهی یک فنجان، آغاز یک روایت تازه. به روایت چایسا خوش آمدی.','religious':'امیدواریم روزگارت سرشار از آرامش، تندرستی و برکت باشد. خوشحالیم که می‌توانیم گوشه‌ای از لحظه‌های خوبت را با چایسا همراه شویم.','mystic':'در میان شتاب روزگار، گاهی یک مکث کوتاه کافی‌ست؛ یک عطر، یک فنجان، و بازگشت به روشنایی درون. به خلوت دل‌نشین چایسا دعوتی.','humor':'ورود به چایسا ممکن است باعث لبخند، انتخاب‌های خوشمزه و دلتنگی برای یک فنجان دیگر شود! مسئولیت این اتفاقات با خودت؛ ما فقط دعوتت کردیم.'};
const inviteLabels={'luxury':'لوکس و رسمی','friendly':'صمیمی و دوستانه','art':'هنری و شاعرانه','religious':'مذهبی و معنوی','mystic':'عارفانه و تأمل‌برانگیز','humor':'طنز و شوخ‌طبعانه'};
class InvitePage extends StatefulWidget{const InvitePage({super.key});@override State<InvitePage> createState()=>_InviteState();}
class _InviteState extends State<InvitePage>{final name=TextEditingController(),family=TextEditingController(),title=TextEditingController();String style='luxury',link='',message='';@override void dispose(){name.dispose();family.dispose();title.dispose();super.dispose();}void make(){if(name.text.trim().isEmpty)return;final params={'name':name.text.trim(),'style':style};if(family.text.trim().isNotEmpty)params['surname']=family.text.trim();if(title.text.trim().isNotEmpty)params['title']=title.text.trim();link=Uri.parse('${site}invitation.html').replace(queryParameters:params).toString();final full=[name.text.trim(),family.text.trim()].where((x)=>x.isNotEmpty).join(' ');final greeting=title.text.trim().isEmpty?full:'$full، ${title.text.trim()}';message='سلام $greeting 🌿\n\n${inviteText[style]}\n\nخوشحال می‌شویم مهمان دنیای چایسا باشی:\n$link\n\nبا مهر، چایسا';setState((){});}@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('ساخت دعوت‌نامه اختصاصی')),body:ListView(padding:const EdgeInsets.all(18),children:[const Text('برای هر دوست، یک دعوت با نام و حال‌وهوای دلخواهت بساز. بدون نیاز به ربات یا تنظیمات اضافی.',style:TextStyle(height:1.9)),TextField(controller:name,decoration:const InputDecoration(labelText:'نام مخاطب *')),TextField(controller:family,decoration:const InputDecoration(labelText:'نام خانوادگی (اختیاری)')),TextField(controller:title,decoration:const InputDecoration(labelText:'خطاب دلخواه (اختیاری)')),const SizedBox(height:12),DropdownButtonFormField(value:style,items:inviteLabels.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value))).toList(),onChanged:(v)=>setState(()=>style=v??'luxury')),const SizedBox(height:12),FilledButton(onPressed:make,child:const Text('ساخت دعوت‌نامه')),if(link.isNotEmpty)...[const Text('لینک اختصاصی مخاطب'),SelectableText(link),OutlinedButton(onPressed:()=>Clipboard.setData(ClipboardData(text:link)),child:const Text('کپی لینک')),const Text('متن آماده برای ارسال'),SelectableText(message),FilledButton(onPressed:()=>Clipboard.setData(ClipboardData(text:message)),child:const Text('کپی متن کامل دعوت‌نامه')),OutlinedButton(onPressed:()=>openUrl('https://t.me/share/url?url=${Uri.encodeComponent(link)}&text=${Uri.encodeComponent(message)}'),child:const Text('ارسال از طریق تلگرام')),const Text('اطلاعات حساس را در لینک دعوت‌نامه وارد نکن.',style:TextStyle(fontSize:11,color:muted))]])));}

class ExitPage extends StatelessWidget{const ExitPage({super.key});@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(backgroundColor:forest,body:Center(child:Container(margin:const EdgeInsets.all(22),padding:const EdgeInsets.all(28),decoration:BoxDecoration(border:Border.all(color:gold),borderRadius:BorderRadius.circular(25)),child:Column(mainAxisSize:MainAxisSize.min,children:[Image.asset('assets/chaysa_logo.png',height:70),const SizedBox(height:20),const Text('فعلاً خداحافظ 😢',style:TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.bold)),const Text('... ولی قول بده زود برگردی 🙏',style:TextStyle(color:Color(0xFFF0D99E),fontSize:19)),const SizedBox(height:20),OutlinedButton(onPressed:()=>SystemNavigator.pop(),style:OutlinedButton.styleFrom(foregroundColor:gold,side:const BorderSide(color:gold)),child:const Text('خدا نگهدارت باشه'))])))));}
).hasMatch(id))return 'شناسه عددی گفت‌وگوی تلگرام را وارد کنید.';
  if(messenger=='rubika'&&!RegExp(r'^[A-Za-z0-9_-]{12,80}$').hasMatch(id))return 'شناسه دریافتی از ربات روبیکا را وارد کنید.';
  return messenger.isEmpty?'پیام‌رسان را انتخاب کنید.':null;
 }
 Future<void> submit()async{
  if(busy||registered)return;
  if(!formKey.currentState!.validate())return;
  if(!accepted){setState(()=>status='برای ثبت سفارش، تأیید صحت اطلاعات الزامی است.');return;}
  setState((){busy=true;status='در حال ثبت سفارش...';});
  final customer=<String,String>{
   'name':name.text.trim(),'family':family.text.trim(),'contact':contact.text.trim(),
   'messengerPlatform':messenger,'messengerId':messengerId.text.trim(),
   'province':province.text.trim(),'city':city.text.trim(),'address':address.text.trim(),
   'postal':normalizeOrderDigits(postal.text).replaceAll(RegExp(r'[^0-9]'),''),
   'notes':notes.text.trim().isEmpty?'ندارد':notes.text.trim(),
  };
  final payload=buildOrderPayload(customer:customer,cart:widget.cart,termsAcceptedAt:DateTime.now().toUtc().toIso8601String());
  final client=HttpClient()..connectionTimeout=const Duration(seconds:8);
  try{
   final request=await client.postUrl(Uri.parse('${site}api/orders')).timeout(const Duration(seconds:12));
   request.headers.contentType=ContentType.json;request.headers.set(HttpHeaders.acceptHeader,'application/json');
   request.write(jsonEncode(payload));
   final response=await request.close().timeout(const Duration(seconds:20));
   final textBody=await response.transform(utf8.decoder).join();
   dynamic decoded;try{decoded=jsonDecode(textBody);}catch(_){decoded=null;}
   if(decoded is! Map||response.statusCode<200||response.statusCode>=300||decoded['ok']!=true)throw Exception(decoded is Map?(decoded['error']?.toString()??'ثبت سفارش انجام نشد.'):'پاسخ معتبر از سرور دریافت نشد.');
   final orderId=(decoded['orderId']??'').toString();
   if(orderId.isEmpty)throw Exception('پاسخ سرور شناسه سفارش ندارد؛ پیش از تلاش مجدد با پشتیبانی چایسا هماهنگ کنید.');
   final invoiceText=(decoded['invoice']??'').toString();
   final notificationOk=decoded['notificationStatus']=='sent'&&decoded['notificationStatusSaved']==true;
   final customerOk=decoded['customerDeliveryStatus']=='sent';
   final delivery=customerOk?'فاکتور به پیام‌رسان انتخابی شما ارسال شد.':'ارسال فاکتور به پیام‌رسان انتخابی تأیید نشد؛ شناسه سفارش را نگه دارید.';
   final admin=notificationOk?'اعلان سفارش به هر دو گیرنده ارسال شد.':'سفارش ثبت شده، اما ارسال پیش‌فاکتور برای مدیران کامل تأیید نشده است.';
   if(!mounted)return;
   setState((){registered=true;busy=false;invoice=invoiceText;status='سفارش با شناسه $orderId ثبت شد. $admin $delivery سفارش را دوباره ثبت نکنید.';});
   widget.onOrderRegistered();
  }catch(error){
   if(mounted)setState((){busy=false;status='نتیجه ثبت سفارش قطعی نیست: ${error.toString().replaceFirst('Exception: ','')} اگر پاسخ سرور قطع شده باشد، ممکن است سفارش ثبت شده باشد؛ پیش از ارسال دوباره با پشتیبانی چایسا هماهنگ کنید.';});
  }finally{client.close(force:true);if(mounted&&busy)setState(()=>busy=false);}
 }
 Widget _field(TextEditingController controller,String label,{String? Function(String?)? validator,int maxLines=1,TextInputType? keyboardType,String? hint})=>Padding(padding:const EdgeInsets.only(bottom:10),child:TextFormField(controller:controller,validator:validator??_required,maxLines:maxLines,keyboardType:keyboardType,decoration:InputDecoration(labelText:label,hintText:hint,alignLabelWithHint:maxLines>1)));
 @override Widget build(BuildContext context)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('اطلاعات و ثبت سفارش')),body:Form(key:formKey,child:ListView(padding:const EdgeInsets.all(18),children:[
  const Text('اطلاعات زیر برای ثبت سفارش و هماهنگی تحویل لازم است. قیمت نهایی در سرور چایسا محاسبه می‌شود و پس از ثبت، فاکتور و شناسه سفارش صادر خواهد شد.',style:TextStyle(height:1.9)),
  const SizedBox(height:14),_field(name,'نام *'),_field(family,'نام خانوادگی *'),_field(contact,'شماره تماس *',keyboardType:TextInputType.phone),
  DropdownButtonFormField<String>(initialValue:messenger.isEmpty?null:messenger,decoration:const InputDecoration(labelText:'پیام‌رسان انتخابی *'),items:const [DropdownMenuItem(value:'telegram',child:Text('تلگرام')),DropdownMenuItem(value:'rubika',child:Text('روبیکا'))],onChanged:registered?null:(v)=>setState(()=>messenger=v??''),validator:(_)=>messenger.isEmpty?'پیام‌رسان را انتخاب کنید.':null),
  const SizedBox(height:10),_field(messengerId,'شناسه گفت‌وگو در پیام‌رسان *',validator:_validateMessenger,hint:messenger=='telegram'?'شناسه عددی تلگرام':messenger=='rubika'?'شناسه دریافتی از ربات روبیکا':'ابتدا پیام‌رسان را انتخاب کنید'),
  if(messenger=='rubika')const Padding(padding:EdgeInsets.only(bottom:10),child:Text('ربات چایسا را باز کنید و Start را بزنید؛ شناسه گفت‌وگو را از ربات دریافت و اینجا وارد کنید.',style:TextStyle(fontSize:12,color:muted))),
  _field(province,'استان *'),_field(city,'شهر *'),_field(address,'نشانی دقیق محل تحویل *',maxLines:3),_field(postal,'کد پستی ۱۰ رقمی *',keyboardType:TextInputType.number,validator:_validatePostal),_field(notes,'توضیحات تحویل * (در صورت نداشتن، «ندارد» بنویسید)',maxLines:2),
  Card(color:const Color(0xFFFFFCF4),child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   const Text('خلاصه سفارش',style:TextStyle(fontWeight:FontWeight.bold,color:forest)),
   ...widget.cart.entries.map((e){final p=_product(e.key);return Padding(padding:const EdgeInsets.symmetric(vertical:4),child:Text('${p?.name??e.key} × ${fa('${e.value}')}'));}),
   const Divider(),Text('جمع تقریبی: ${estimatedTotal.toString().replaceAllMapped(RegExp(r'\\B(?=(\\d{3})+(?!\\d))'),(_)=>',')} تومان',style:const TextStyle(fontWeight:FontWeight.bold)),
   const Text('این مبلغ قطعی نیست؛ قیمت و جمع نهایی را سرور هنگام ثبت سفارش محاسبه می‌کند.',style:TextStyle(fontSize:11,color:muted)),
  ]))),
  CheckboxListTile(value:accepted,onChanged:registered?null:(v)=>setState(()=>accepted=v??false),controlAffinity:ListTileControlAffinity.leading,title:const Text('تمام اطلاعات واردشده، از جمله نام، شماره تماس، شناسه پیام‌رسان، استان، شهر، نشانی و کد پستی را بررسی و تأیید می‌کنم. مسئولیت صحت اطلاعات بر عهده من است.',style:TextStyle(fontSize:12,height:1.7)),contentPadding:EdgeInsets.zero),
  const Text('اطلاعات برای ثبت سفارش، هماهنگی تحویل و ارسال فاکتور به پیام‌رسان انتخابی به سامانه چایسا منتقل می‌شود.',style:TextStyle(fontSize:11,color:muted,height:1.7)),
  const SizedBox(height:12),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:busy||registered?null:submit,icon:Icon(registered?Icons.check:Icons.send),label:Text(busy?'در حال ثبت...':registered?'سفارش ثبت شد':'تأیید و ارسال سفارش'))),
  if(status.isNotEmpty)Padding(padding:const EdgeInsets.only(top:12),child:Text(status,style:TextStyle(color:registered?forest:Colors.deepOrange,height:1.8,fontWeight:FontWeight.w600))),
  if(invoice.isNotEmpty)...[
   const SizedBox(height:12),const Text('فاکتور ثبت‌شده',style:TextStyle(fontWeight:FontWeight.bold,color:forest)),
   SelectableText(invoice,style:const TextStyle(height:1.7)),
   OutlinedButton.icon(onPressed:()=>Clipboard.setData(ClipboardData(text:invoice)),icon:const Icon(Icons.copy),label:const Text('کپی فاکتور')),
  ],
 ]))));
}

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
 String _compact(String value)=>value.toLowerCase().replaceAll(RegExp(r'[\\s\\u200c\\u200f\\u200e.,،!؟؛:_\\-]+'),'');
 String? _validate(){
  if(first.text.trim().isEmpty||last.text.trim().isEmpty)return 'تکمیل نام و نام خانوادگی الزامی است.';
  final id=telegram.text.trim().replaceFirst(RegExp(r'^@'),'');
  if(!RegExp(r'^[A-Za-z0-9_]{5,32}$').hasMatch(id))return 'لطفاً آیدی تلگرام را درست وارد کنید؛ فقط حروف انگلیسی، عدد و زیرخط مجاز است.';
  if(q.text.trim().isEmpty)return 'متن پرسش نمی‌تواند خالی باشد.';
  final raw=q.text.trim();
  final linkPattern=RegExp(r'(https?://|www\\.|t\\.me/|telegram\\.me/|bit\\.ly/|tinyurl\\.com/|[a-z0-9-]+\\.(com|net|org|ir|io|co)(/|\\b))',caseSensitive:false);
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
  final client=HttpClient()..connectionTimeout=const Duration(seconds:8);
  try{
   final request=await client.postUrl(Uri.parse(questionApi)).timeout(const Duration(seconds:12));
   request.headers.contentType=ContentType.json;
   request.headers.set(HttpHeaders.acceptHeader,'application/json');
   request.write(jsonEncode(buildQuestionPayload(
    firstName:first.text,
    lastName:last.text,
    question:q.text,
    telegramUsername:telegram.text,
   )));
   final response=await request.close().timeout(const Duration(seconds:15));
   final responseText=await response.transform(utf8.decoder).join();
   final body=jsonDecode(responseText);
   if(response.statusCode<200||response.statusCode>=300||body is! Map||body['ok']!=true)throw Exception();
   if(!mounted)return;
   setState((){status='پرسشت با موفقیت ثبت شد. همکاران چایسا از طریق تلگرام پاسخ می‌دن.';q.clear();telegram.clear();});
  }catch(_){
   if(mounted)setState(()=>status='ارسال ناموفق بود؛ اتصال اینترنت را بررسی کن و دوباره تلاش کن.');
  }finally{
   client.close(force:true);
   if(mounted)setState(()=>busy=false);
  }
 }
 @override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('پرسش از شما، پاسخ از ما')),body:ListView(padding:const EdgeInsets.all(18),children:[
  const Text('سؤال، ابهام یا پیشنهادت رو برامون بنویس. همکاران چایسا بررسی می‌کنن و پاسخ رو در تلگرام می‌فرستن.',style:TextStyle(height:1.9)),
  const SizedBox(height:15),TextField(controller:first,decoration:const InputDecoration(labelText:'نام *')),const SizedBox(height:10),TextField(controller:last,decoration:const InputDecoration(labelText:'نام خانوادگی *')),
  const SizedBox(height:10),Row(children:[Container(padding:const EdgeInsets.symmetric(horizontal:16,vertical:17),decoration:BoxDecoration(color:const Color(0xFFEFECE4),borderRadius:BorderRadius.circular(12)),child:const Text('@',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold,color:forest))),const SizedBox(width:8),Expanded(child:TextField(controller:telegram,decoration:const InputDecoration(labelText:'آیدی تلگرام *',hintText:'username',helperText:'بدون علامت @ وارد کن')))]),
  const SizedBox(height:12),TextField(controller:q,maxLength:2000,maxLines:4,decoration:const InputDecoration(labelText:'متن پرسش *',alignLabelWithHint:true)),
  const SizedBox(height:10),const Text('ارسال لینک و محتوای توهین‌آمیز مجاز نیست. اطلاعات شما فقط برای پاسخ‌گویی به همین درخواست استفاده می‌شه.',style:TextStyle(fontSize:12,color:muted,height:1.8)),
  const SizedBox(height:12),FilledButton(onPressed:busy?null:send,child:Text(busy?'در حال ارسال...':'ارسال پرسش')),
  if(status.isNotEmpty)Padding(padding:const EdgeInsets.only(top:10),child:Text(status,textAlign:TextAlign.center,style:const TextStyle(height:1.8)))
 ])));
}

const inviteText={'luxury':'با سلیقه‌ای از جنس آرامش، به دنیای عطرها و طعم‌های منتخب چایسا دعوتی. امیدواریم این همراهی برایت دل‌نشین و به‌یادماندنی باشد.','friendly':'گفتیم یک گوشه دنج از دنیای چایسا را با تو قسمت کنیم. بیا تا از عطر چای و طعم لحظه‌های خوب، کنار هم لذت ببریم.','art':'گاهی یک عطر، پنجره‌ای به خاطره‌ای دور است؛ و گاهی یک فنجان، آغاز یک روایت تازه. به روایت چایسا خوش آمدی.','religious':'امیدواریم روزگارت سرشار از آرامش، تندرستی و برکت باشد. خوشحالیم که می‌توانیم گوشه‌ای از لحظه‌های خوبت را با چایسا همراه شویم.','mystic':'در میان شتاب روزگار، گاهی یک مکث کوتاه کافی‌ست؛ یک عطر، یک فنجان، و بازگشت به روشنایی درون. به خلوت دل‌نشین چایسا دعوتی.','humor':'ورود به چایسا ممکن است باعث لبخند، انتخاب‌های خوشمزه و دلتنگی برای یک فنجان دیگر شود! مسئولیت این اتفاقات با خودت؛ ما فقط دعوتت کردیم.'};
const inviteLabels={'luxury':'لوکس و رسمی','friendly':'صمیمی و دوستانه','art':'هنری و شاعرانه','religious':'مذهبی و معنوی','mystic':'عارفانه و تأمل‌برانگیز','humor':'طنز و شوخ‌طبعانه'};
class InvitePage extends StatefulWidget{const InvitePage({super.key});@override State<InvitePage> createState()=>_InviteState();}
class _InviteState extends State<InvitePage>{final name=TextEditingController(),family=TextEditingController(),title=TextEditingController();String style='luxury',link='',message='';@override void dispose(){name.dispose();family.dispose();title.dispose();super.dispose();}void make(){if(name.text.trim().isEmpty)return;final params={'name':name.text.trim(),'style':style};if(family.text.trim().isNotEmpty)params['surname']=family.text.trim();if(title.text.trim().isNotEmpty)params['title']=title.text.trim();link=Uri.parse('${site}invitation.html').replace(queryParameters:params).toString();final full=[name.text.trim(),family.text.trim()].where((x)=>x.isNotEmpty).join(' ');final greeting=title.text.trim().isEmpty?full:'$full، ${title.text.trim()}';message='سلام $greeting 🌿\n\n${inviteText[style]}\n\nخوشحال می‌شویم مهمان دنیای چایسا باشی:\n$link\n\nبا مهر، چایسا';setState((){});}@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('ساخت دعوت‌نامه اختصاصی')),body:ListView(padding:const EdgeInsets.all(18),children:[const Text('برای هر دوست، یک دعوت با نام و حال‌وهوای دلخواهت بساز. بدون نیاز به ربات یا تنظیمات اضافی.',style:TextStyle(height:1.9)),TextField(controller:name,decoration:const InputDecoration(labelText:'نام مخاطب *')),TextField(controller:family,decoration:const InputDecoration(labelText:'نام خانوادگی (اختیاری)')),TextField(controller:title,decoration:const InputDecoration(labelText:'خطاب دلخواه (اختیاری)')),const SizedBox(height:12),DropdownButtonFormField(value:style,items:inviteLabels.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value))).toList(),onChanged:(v)=>setState(()=>style=v??'luxury')),const SizedBox(height:12),FilledButton(onPressed:make,child:const Text('ساخت دعوت‌نامه')),if(link.isNotEmpty)...[const Text('لینک اختصاصی مخاطب'),SelectableText(link),OutlinedButton(onPressed:()=>Clipboard.setData(ClipboardData(text:link)),child:const Text('کپی لینک')),const Text('متن آماده برای ارسال'),SelectableText(message),FilledButton(onPressed:()=>Clipboard.setData(ClipboardData(text:message)),child:const Text('کپی متن کامل دعوت‌نامه')),OutlinedButton(onPressed:()=>openUrl('https://t.me/share/url?url=${Uri.encodeComponent(link)}&text=${Uri.encodeComponent(message)}'),child:const Text('ارسال از طریق تلگرام')),const Text('اطلاعات حساس را در لینک دعوت‌نامه وارد نکن.',style:TextStyle(fontSize:11,color:muted))]])));}

class ExitPage extends StatelessWidget{const ExitPage({super.key});@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(backgroundColor:forest,body:Center(child:Container(margin:const EdgeInsets.all(22),padding:const EdgeInsets.all(28),decoration:BoxDecoration(border:Border.all(color:gold),borderRadius:BorderRadius.circular(25)),child:Column(mainAxisSize:MainAxisSize.min,children:[Image.asset('assets/chaysa_logo.png',height:70),const SizedBox(height:20),const Text('فعلاً خداحافظ 😢',style:TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.bold)),const Text('... ولی قول بده زود برگردی 🙏',style:TextStyle(color:Color(0xFFF0D99E),fontSize:19)),const SizedBox(height:20),OutlinedButton(onPressed:()=>SystemNavigator.pop(),style:OutlinedButton.styleFrom(foregroundColor:gold,side:const BorderSide(color:gold)),child:const Text('خدا نگهدارت باشه'))])))));}
