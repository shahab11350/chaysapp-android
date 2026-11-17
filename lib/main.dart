import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

class ChaysaLogo extends StatelessWidget {
 const ChaysaLogo({super.key, required this.height, this.light=false});
 final double height;
 final bool light;
 @override
 Widget build(BuildContext context) {
  final logo = SizedBox(
   height: height,
   child: FittedBox(
    fit: BoxFit.contain,
    child: Image.asset('assets/chaysa_logo.png', height: height, fit: BoxFit.contain),
   ),
  );
  if (!light) return logo;
  return Container(
   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
   decoration: BoxDecoration(color: ivory, borderRadius: BorderRadius.circular(10)),
   child: logo,
  );
 }
}

void main()=>runApp(const ChaysaApp());
const burgundy=Color(0xFF48213B), coral=Color(0xFFE85D75), blush=Color(0xFFF4A6A8), lavender=Color(0xFFB9A0D8), ivory=Color(0xFFFFF0E8);
const forest=burgundy, green=coral, gold=lavender, paper=ivory, ink=burgundy, muted=Color(0xFF777777);
const site='https://chaysa.up.railway.app/';
const chaysaSite = site;
const Map<String, String> chaysaRoutes = {
  'محصولات': '${chaysaSite}products.html',
  'دعوت دوستان': '${chaysaSite}invitation.html',
  'پرسش و پاسخ': '${chaysaSite}index.html#questions',
  'درباره ما': '${chaysaSite}index.html#about',
  'ویدئوهای آموزشی': '${chaysaSite}tutorials.html',
  'موسیقی چایسا': '${chaysaSite}index.html#chaysaMusicPlayer',
};
const questionApi='https://black-mud-3a10.faryadereza.workers.dev/';
const tracks=['c5f7a061-299b-4b1d-a8f4-06743f2aa292','bd6ae157-548b-4b59-a459-7a4b30d97352','69996b36-0658-42e4-8955-d05a9247e799','54319a6b-bb2b-4d49-a1bc-6e04ef23f887'];
const chaysaCompanionAsset='assets/chaysa_companion.glb';
const chaysaCompanionAnimationNames=<String>['Idle','Greeting','Point','Walk','Happy','Dance','Talk'];

final mainShellKey=GlobalKey<_MainShellState>();
class ChaysaApp extends StatelessWidget { const ChaysaApp({super.key,this.enableFirstLaunchPrompt=true,this.enable3DCompanion=true}); final bool enableFirstLaunchPrompt,enable3DCompanion; @override Widget build(BuildContext c)=>MaterialApp(title:'چایسا',debugShowCheckedModeBanner:false,theme:ThemeData(useMaterial3:true,scaffoldBackgroundColor:ivory,colorScheme:ColorScheme.fromSeed(seedColor:burgundy,primary:burgundy,secondary:coral,tertiary:lavender,surface:ivory),appBarTheme:const AppBarTheme(backgroundColor:burgundy,foregroundColor:Colors.white),filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(backgroundColor:coral,foregroundColor:Colors.white)),inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.all(Radius.circular(13))))),builder:(context,child)=>Column(children:[Expanded(child:child??const SizedBox.shrink()),CompactBottomBar(selected:mainShellKey.currentState?.tab??0,onSelect:(v)=>mainShellKey.currentState?.goTab(v))]),home:MainShell(key:mainShellKey,enableFirstLaunchPrompt:enableFirstLaunchPrompt,enable3DCompanion:enable3DCompanion)); }
class CompactBottomBar extends StatelessWidget { const CompactBottomBar({super.key,required this.selected,required this.onSelect}); final int selected; final ValueChanged<int> onSelect; @override Widget build(BuildContext c)=>Material(color:Colors.white,elevation:8,child:SafeArea(top:false,child:Container(height:48,decoration:const BoxDecoration(border:Border(top:BorderSide(color:Color(0xFFE8E3D8)))),child:Row(children:[_item(0,Icons.home_outlined,'خانه'),_item(1,Icons.shopping_bag_outlined,'محصولات')])))); Widget _item(int i,IconData icon,String label)=>Expanded(child:InkWell(onTap:()=>onSelect(i),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon,size:19,color:selected==i?forest:muted),Text(label,style:TextStyle(fontSize:10,color:selected==i?forest:muted,fontWeight:selected==i?FontWeight.bold:FontWeight.normal))]))); }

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
String formatToman(int value)=>fa(value.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'),(_)=>','));
String buildCartHandoffUrl(List<Map<String, Object>> items) {
  final token = base64Url.encode(utf8.encode(jsonEncode(items)));
  return Uri.parse('${site}products.html')
      .replace(queryParameters: {'chaysaAppCart': token})
      .toString();
}


String buildInvitationUrl({
  required String name,
  String surname = '',
  String title = '',
  String style = 'luxury',
}) {
  final params = <String, String>{'name': name.trim(), 'style': style};
  if (surname.trim().isNotEmpty) params['surname'] = surname.trim();
  if (title.trim().isNotEmpty) params['title'] = title.trim();
  return Uri.parse('${site}invitation.html')
      .replace(queryParameters: params)
      .toString();
}

Widget chaysaExitButton(BuildContext context) => IconButton(
  tooltip: 'خروج از فروشگاه',
  padding: EdgeInsets.zero,
  constraints: const BoxConstraints.tightFor(width: 36, height: 36),
  onPressed: () {
    mainShellKey.currentState?.react('هر وقت بخوای، چایسا منتظرته.');
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(builder: (_) => const ExitPage()),
    );
  },
  icon: const Icon(Icons.exit_to_app, color: burgundy),
);

String normalizeChaysaText(String value) => value
    .toLowerCase()
    .replaceAll('ك', 'ک')
    .replaceAll('ي', 'ی')
    .replaceAll('ى', 'ی')
    .replaceAll('ة', 'ه')
    .replaceAll('ۀ', 'ه')
    .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
    .replaceAll(RegExp(r'[^a-z0-9\u0600-\u06FF]+'), '');

bool containsChaysaLink(String value) {
  final dotted = value
      .toLowerCase()
      .replaceAll(
        RegExp(r'([a-z0-9-]{2,})\s+dot\s+([a-z]{2,})', caseSensitive: false),
        r'$1.$2',
      )
      .replaceAll(
        RegExp(
          r'\s*(?:\[\s*dot\s*\]|\(\s*dot\s*\)|\{\s*dot\s*\})\s*',
          caseSensitive: false,
        ),
        '.',
      )
      .replaceAll(RegExp(r'\s+'), '');
  final explicitLink = RegExp(
    r'(https?://|www\.|t\.me/|telegram\.me/|bit\.ly/|tinyurl\.com/|wa\.me/|whatsapp\.com/|instagram\.com/|rubika\.ir/|ble\.ir/|bale\.ai/)',
    caseSensitive: false,
  );
  final domain = RegExp(
    r'[a-z0-9-]{2,}\.(com|net|org|ir|io|co|app|dev|me|ai|info|biz|xyz|shop|site|online|tech|store)(/|[?#]|$)',
    caseSensitive: false,
  );
  if (explicitLink.hasMatch(dotted) || domain.hasMatch(dotted)) return true;

  final compact = normalizeChaysaText(value);
  const obfuscatedMarkers = [
    'http', 'https', 'www', 'tme', 'telegramme', 'bitly',
    'tinyurl', 'wame', 'whatsappcom', 'instagramcom', 'rubikair', 'bleir', 'baleai',
  ];
  return obfuscatedMarkers.any(compact.contains);
}

bool containsChaysaAbuse(String value) {
  final normalized = normalizeChaysaText(value);
  const blockedWords = [
    'کسکش', 'کیر', 'جنده', 'حرومزاده', 'مادرجنده',
    'بیناموس', 'بیشرف', 'گوهخور', 'کثافت', 'لاشی',
  ];
  return blockedWords.any(
    (word) => normalized.contains(normalizeChaysaText(word)),
  );
}

bool containsChaysaThreat(String value) {
  final normalized = normalizeChaysaText(value);
  const threatPhrases = [
    'میکشمت',
    'میزنمت',
    'بهتاسیبمیزنم',
    'حسابتورمیرسم',
    'پیداتمیکنم',
    'آبروتومیبریم',
    'تهدیدتمیکنم',
    'میامسراغت',
    'خفهتمیکنم',
  ];
  return threatPhrases.any(normalized.contains);
}

bool containsChaysaSpam(String value) {
  final normalized = normalizeChaysaText(value);
  const spamPhrases = [
    'درآمدتضمینی',
    'کسبدرآمدازخانه',
    'عضوکانالماشوو',
    'بهکانالماعضوشو',
    'فالوکن',
    'فالوکنید',
    'لینکدربیوببین',
    'سیگنالخرید',
    'پیامبههمهارسالکن',
    'تبلیغخودم',
  ];
  return spamPhrases.any(normalized.contains);
}

String? validateQuestionForm({
  required String firstName,
  required String lastName,
  required String telegramUsername,
  required String question,
}) {
  final first = firstName.trim();
  final last = lastName.trim();
  final username = telegramUsername.trim();
  final message = question.trim();
  if (first.isEmpty || last.isEmpty) return 'تکمیل نام و نام خانوادگی الزامی است.';
  if (first.length > 60 || last.length > 60) return 'نام و نام خانوادگی باید حداکثر ۶۰ نویسه باشند.';
  if (containsChaysaLink(first) || containsChaysaLink(last)) return 'در فیلد نام و نام خانوادگی نمی‌توان لینک وارد کرد.';
  if (username.startsWith('@')) return 'علامت @ از قبل کنار فیلد قرار دارد؛ آیدی را بدون آن وارد کن.';
  if (!RegExp(r'^[A-Za-z][A-Za-z0-9_]{4,31}$').hasMatch(username)) {
    return 'آیدی تلگرام باید ۵ تا ۳۲ نویسه و شامل حروف انگلیسی، عدد یا زیرخط باشد و با حرف شروع شود.';
  }
  if (message.isEmpty) return 'متن پرسش نمی‌تواند خالی باشد.';
  if (message.length > 2000) return 'متن پرسش باید حداکثر ۲۰۰۰ نویسه باشد.';
  if (containsChaysaLink(message)) return 'قرار دادن لینک در متن پرسش امکان‌پذیر نیست.';
  if (containsChaysaAbuse(first) || containsChaysaAbuse(last) || containsChaysaAbuse(message)) {
    return 'استفاده از الفاظ توهین‌آمیز مجاز نیست.';
  }
  if (containsChaysaThreat(message)) return 'متن پرسش نباید شامل تهدید یا آزار باشد.';
  if (containsChaysaSpam(message)) return 'ارسال تبلیغات و پیام‌های ناخواسته مجاز نیست.';
  return null;
}

const String cartImportScript = r'''
(function () {
  try {
    if (window.__chaysaCartImportStatus) {
      return window.__chaysaCartImportStatus === 'done';
    }
    const token = new URLSearchParams(window.location.search).get('chaysaAppCart');
    if (!token) return true;
    const normalized = token.replace(/-/g, '+').replace(/_/g, '/');
    const padded = normalized + '='.repeat((4 - normalized.length % 4) % 4);
    const binary = window.atob(padded);
    const bytes = new Uint8Array(binary.length);
    for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
    const items = JSON.parse(new TextDecoder('utf-8').decode(bytes));
    if (!Array.isArray(items) || items.length === 0) {
      throw new Error('سبد خرید خالی است');
    }
    const categoryCards = Array.from(document.querySelectorAll('.category-card'));
    if (!categoryCards.length) throw new Error('دسته‌بندی‌های محصولات پیدا نشد');
    for (const item of items) {
      const code = String(item.code || '').replace(/\D/g, '');
      const qty = Number(item.qty);
      const category = String(item.category || '').trim();
      if (!code || !Number.isInteger(qty) || qty < 1 || qty > 999) {
        throw new Error('اطلاعات یکی از اقلام سفارش معتبر نیست');
      }
      const categoryCard = categoryCards.find((card) =>
        card.querySelector('summary h3')?.textContent.trim() === category
      );
      if (!categoryCard) throw new Error('دسته‌بندی محصول پیدا نشد: ' + category);
      const summary = categoryCard.querySelector('summary');
      if (!summary) throw new Error('دسته‌بندی قابل باز شدن نیست');
      summary.click();
      const productCard = Array.from(document.querySelectorAll('.product-card')).find((card) => {
        const codeText = card.querySelector('.product-info small')?.textContent || '';
        return codeText.replace(/\D/g, '') === code;
      });
      if (!productCard) throw new Error('شناسه کالا در سایت پیدا نشد: ' + code);
      const addButton = productCard.querySelector('.add-to-invoice');
      if (!addButton) throw new Error('دکمه افزودن به فاکتور پیدا نشد');
      for (let count = 0; count < qty; count++) addButton.click();
      const backButton = document.querySelector('.back-products');
      if (backButton) backButton.click();
    }
    const finishButton = document.querySelector('.finish-selection');
    if (finishButton) finishButton.click();
    const checkoutButton = document.querySelector('.go-checkout');
    if (checkoutButton) checkoutButton.click();
    window.__chaysaCartImportStatus = 'done';
    return true;
  } catch (error) {
    const clearButton = document.querySelector('.clear-invoice');
    if (clearButton) clearButton.click();
    const backButton = document.querySelector('.back-products');
    if (backButton) backButton.click();
    window.__chaysaCartImportStatus = 'error';
    window.__chaysaCartImportMessage = String(error && error.message ? error.message : error);
    return false;
  }
})();
''';
String jalaliDate(DateTime d){final md=[0,31,59,90,120,151,181,212,243,273,304,334];var gy=d.year;var jy=0;if(gy>1600){jy=979;gy-=1600;}else{jy=0;gy-=621;}final gy2=d.month>2?gy+1:gy;var days=365*gy+(gy2+3)~/4-(gy2+99)~/100+(gy2+399)~/400-80+d.day+md[d.month-1];jy+=33*(days~/12053);days%=12053;jy+=4*(days~/1461);days%=1461;if(days>365){jy+=(days-1)~/365;days=(days-1)%365;}final jm=days<186?1+days~/31:7+(days-186)~/30;final jd=days<186?1+days%31:1+(days-186)%30;return fa('$jy/${jm.toString().padLeft(2,'0')}/${jd.toString().padLeft(2,'0')}');}
Future<void> openUrl(String s) async { await launchUrl(Uri.parse(s),mode:LaunchMode.externalApplication); }

class MainShell extends StatefulWidget { const MainShell({super.key,this.enableFirstLaunchPrompt=true,this.enable3DCompanion=true}); final bool enableFirstLaunchPrompt,enable3DCompanion; @override State<MainShell> createState()=>_MainShellState(); }
class _MainShellState extends State<MainShell>{
 int tab=0,track=0; String category='همه',query=''; List<Product> products=fallbackCatalog(); bool synced=false,showMore=false,showCart=false; final Map<String,int> cart={}; DateTime now=DateTime.now(); late Timer timer; Timer? _mascotResetTimer; String customerName='',mascotLine='',mascotAnimation='Idle'; bool mascotForward=false; OverlayEntry? _mascotOverlay; bool _namePromptStarted=false;
 @override void initState(){super.initState();timer=Timer.periodic(const Duration(seconds:1),(_){if(mounted)setState(()=>now=DateTime.now());});WidgetsBinding.instance.addPostFrameCallback((_){if(!mounted)return;_ensureMascotOverlay();if(widget.enableFirstLaunchPrompt)_loadCustomerIdentity();});}
 @override void dispose(){timer.cancel();_mascotResetTimer?.cancel();_mascotOverlay?.remove();_mascotOverlay=null;super.dispose();}
 void _ensureMascotOverlay(){
  if(_mascotOverlay!=null)return;
  _mascotOverlay=OverlayEntry(builder:(_)=>Positioned(
   right:10,bottom:88,
   child:Directionality(textDirection:TextDirection.rtl,child:Material(color:Colors.transparent,child:Row(
    mainAxisSize:MainAxisSize.min,
    children:[
     GestureDetector(
      behavior:HitTestBehavior.translucent,
      onTap:()=>react(customerName.isEmpty?'بفرما چایی ☕':'$customerName جان، بفرما چایی ☕'),
      child:AnimatedSlide(
       offset:mascotForward?const Offset(-.10,-.07):Offset.zero,
       duration:const Duration(milliseconds:240),
       curve:Curves.easeOutBack,
       child:AnimatedScale(
        scale:mascotForward?1.10:1,
        duration:const Duration(milliseconds:240),
        curve:Curves.easeOutBack,
        child:ChaysaMascot(size:66,animationName:mascotAnimation,use3D:widget.enable3DCompanion),
       ),
      ),
     ),
     if(mascotLine.isNotEmpty) ...[
      const SizedBox(width:6),
      IgnorePointer(
       child:Container(
        constraints:const BoxConstraints(maxWidth:158),
        padding:const EdgeInsets.symmetric(horizontal:11,vertical:8),
        decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16),border:Border.all(color:blush),boxShadow:[BoxShadow(color:burgundy.withOpacity(.12),blurRadius:10,offset:const Offset(0,3))]),
        child:Text(mascotLine,textAlign:TextAlign.center,style:const TextStyle(color:burgundy,fontSize:12,height:1.6,fontWeight:FontWeight.w600)),
       ),
      ),
     ],
    ],
   ))),
  ));
  Overlay.of(context,rootOverlay:true).insert(_mascotOverlay!);
 }
 Duration _mascotActionDuration(String animation){
  const durations=<String,Duration>{
   'Greeting':Duration(milliseconds:2050),
   'Point':Duration(milliseconds:1550),
   'Walk':Duration(milliseconds:1100),
   'Happy':Duration(milliseconds:1450),
   'Dance':Duration(milliseconds:2500),
   'Talk':Duration(milliseconds:1100),
  };
  return durations[animation]??const Duration(milliseconds:1700);
 }
 void react(String? line,{String animation='Greeting'}){
  if(!mounted)return;
  mascotForward=true;
  mascotAnimation=chaysaCompanionAnimationNames.contains(animation)?animation:'Greeting';
  if(line!=null&&line.trim().isNotEmpty)mascotLine=line.trim();
  _mascotResetTimer?.cancel();
  _ensureMascotOverlay();
  _mascotOverlay?.markNeedsBuild();
  _mascotResetTimer=Timer(_mascotActionDuration(mascotAnimation),(){
   if(!mounted)return;
   mascotForward=false;mascotLine='';mascotAnimation='Idle';
   _mascotOverlay?.markNeedsBuild();
  });
 }


 Future<void> _loadCustomerIdentity()async{
  if(_namePromptStarted)return;
  _namePromptStarted=true;
  final prefs=await SharedPreferences.getInstance();
  final saved=prefs.getString('chaysa_customer_name')?.trim();
  if(saved!=null&&saved.isNotEmpty){
   if(mounted){setState(()=>customerName=saved);react('خوش برگشتی $saved جان! ☕');}
   return;
  }
  if(prefs.getBool('chaysa_name_prompt_skipped')==true)return;
  await Future.delayed(const Duration(milliseconds:350));
  if(!mounted)return;
  final controller=TextEditingController();
  final value=await showDialog<String>(context:context,barrierDismissible:false,builder:(dialogContext)=>Directionality(textDirection:TextDirection.rtl,child:AlertDialog(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(22)),content:Column(mainAxisSize:MainAxisSize.min,children:[ChaysaMascot(size:88,animationName:'Greeting',use3D:widget.enable3DCompanion),const SizedBox(height:8),const Text('سلام! به چایسا خوش اومدی ☕',textAlign:TextAlign.center,style:TextStyle(color:burgundy,fontSize:17,fontWeight:FontWeight.bold)),const SizedBox(height:8),const Text('اگه دوست داری اسمت رو بنویس تا از این به بعد با همون صدات کنیم. اجباری نیست.',textAlign:TextAlign.center,style:TextStyle(height:1.8)),const SizedBox(height:12),TextField(controller:controller,autofocus:true,textCapitalization:TextCapitalization.words,decoration:const InputDecoration(hintText:'اسم شما',prefixIcon:Icon(Icons.person_outline)))]),actionsAlignment:MainAxisAlignment.spaceBetween,actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext,''),child:const Text('× رد کردن')),FilledButton(onPressed:()=>Navigator.pop(dialogContext,controller.text.trim()),child:const Text('ثبت اسم'))])));
  controller.dispose();
  if(!mounted)return;
  if(value!=null&&value.trim().isNotEmpty){
   final name=value.trim();
   await prefs.setString('chaysa_customer_name',name);
   if(!mounted)return;
   setState(()=>customerName=name);
   react('$name جان، خوش اومدی! بفرما چایی ☕');
  }else{
   await prefs.setBool('chaysa_name_prompt_skipped',true);
  }
 }
 Future<void> sync()async{final h=HttpClient()..connectionTimeout=const Duration(seconds:8);try{final req=await h.getUrl(Uri.parse('${site}products.html'));final res=await req.close().timeout(const Duration(seconds:12));if(res.statusCode!=200)return;final html=await res.transform(utf8.decoder).join();final found=<Product>[];for(final c in RegExp(r'<details class="card category-card">([\s\S]*?)</details>').allMatches(html)){final b=c.group(1)!;final cat=RegExp(r'<h3>(.*?)</h3>').firstMatch(b)?.group(1)??'';for(final m in RegExp(r'<div class="product-row">\s*<img[^>]*>\s*<div class="product-info">\s*<strong>(.*?)</strong>\s*<small>شناسه کالا:\s*(.*?)</small>\s*</div>\s*<b class="product-price">([^<]+)</b>\s*</div>').allMatches(b)){final price=int.tryParse(m.group(3)!.replaceAll(RegExp(r'[^0-9]'),''))??0;if(price>0)found.add(Product(cat,m.group(1)!,m.group(2)!,price));}}if(found.isNotEmpty&&mounted)setState((){products=found;synced=true;});}catch(_){}finally{h.close(force:true);}}
 List<Product> get visible=>products.where((p)=>(category=='همه'||p.category==category)&&(query.isEmpty||p.name.contains(query)||p.code.contains(query)||p.category.contains(query))).toList();
 int get cartCount=>cart.values.fold(0,(sum,qty)=>sum+qty);
 int get cartTotal=>products.fold(0,(sum,p)=>sum+(cart[p.code]??0)*p.price);
 void openProducts([String? initialQuery]){
  if(!mounted)return;
  react(initialQuery==null?'بریم سراغ طعم‌های تازه؟':'دارم نتیجه‌های جست‌وجوت رو پیدا می‌کنم.',animation:'Walk');
  setState((){tab=1;showCart=false;if(initialQuery!=null)query=initialQuery;});
  if(!synced)sync();
 }
 void addToCart(Product p){
  if((cart[p.code]??0)>=999){react('تعداد این محصول به سقف مجاز رسیده.');return;}
  setState(()=>cart[p.code]=(cart[p.code]??0)+1);
  react('${p.name} به سبدت اضافه شد.',animation:'Happy');
 }
 void changeCartQuantity(Product p,int delta){
  setState((){
   final next=(cart[p.code]??0)+delta;
   if(next<=0)cart.remove(p.code);
   else if(next<=999)cart[p.code]=next;
  });
  react(delta>0?'تعداد ${p.name} بیشتر شد.':'تعداد ${p.name} کمتر شد.',animation:'Point');
 }
 void clearCart(){setState(cart.clear);react('سبد خریدت خالی شد.',animation:'Happy');}
 void openOrderCheckout(){
  if(cart.isEmpty)return;
  react('سبدت رو برای ثبت سفارش آماده کردم.',animation:'Point');
  final items=<Map<String,Object>>[];
  for(final entry in cart.entries){
   final matches=products.where((p)=>p.code==entry.key);
   if(matches.isEmpty){
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('یکی از محصولات سبد در فهرست فعلی پیدا نشد.')));
    return;
   }
   final product=matches.first;
   items.add({'code':product.code,'category':product.category,'qty':entry.value});
  }
  final url=buildCartHandoffUrl(items);
  setState((){tab=0;showCart=false;});
  openSitePage('ثبت سفارش چایسا',url);
 }
 void push(Widget page) {
  debugPrint('CHAYSA_PUSH:${page.runtimeType}');
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(builder: (_) => page),
  );
 }
 void goTab(int v){
  if(!mounted)return;
  Navigator.of(context, rootNavigator: true).popUntil((route)=>route.isFirst);
  if(v==0){react('برگشتیم خونه!');setState((){tab=0;showCart=false;});return;}
  openProducts();
}
bool _websitePageOpen=false;
void openSitePage(String title,String url){
  if(!mounted || _websitePageOpen)return;
  setState(()=>tab=title=='محصولات چایسا'?1:0);
  _websitePageOpen=true;
  Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder:(_)=>ChaysaWebPage(title:title,url:url))).then((_){
    _websitePageOpen=false;
    if(mounted)setState(()=>tab=0);
  });
}
 @override Widget build(BuildContext c)=>Directionality(
  textDirection:TextDirection.rtl,
  child:Scaffold(
   appBar:AppBar(
    leading:tab==1&&showCart?IconButton(tooltip:'بازگشت به محصولات',onPressed:()=>setState(()=>showCart=false),icon:const Icon(Icons.arrow_back)):null,
    title:Row(mainAxisSize:MainAxisSize.min,children:[const SizedBox(width:90,child:ChaysaLogo(height:38))]),
    actions:[
     if(!(tab==1&&showCart))
      SizedBox(width:tab==1?100:120,child:Padding(
       padding:const EdgeInsets.symmetric(vertical:7),
       child:TextField(
        textDirection:TextDirection.rtl,
        onChanged:(v)=>setState(()=>query=v),
        onSubmitted:(v)=>openProducts(v),
        decoration:InputDecoration(
         hintText:'جست‌وجو',
         prefixIcon:const Icon(Icons.search,size:20),
         contentPadding:const EdgeInsets.symmetric(vertical:0,horizontal:8),
         filled:true,
         fillColor:Colors.white,
         border:OutlineInputBorder(borderRadius:BorderRadius.circular(22),borderSide:BorderSide.none),
        ),
       ),
      )),
     if(tab==1&&!showCart)
      IconButton(
       tooltip:'سبد خرید',
       onPressed:(){react('بیا سبد خریدت رو با هم ببینیم.',animation:'Point');setState(()=>showCart=true);},
       icon:Stack(clipBehavior:Clip.none,children:[
        const Icon(Icons.shopping_cart_outlined),
        if(cartCount>0)Positioned(right:-7,top:-7,child:Container(
         padding:const EdgeInsets.all(3),
         decoration:const BoxDecoration(color:gold,shape:BoxShape.circle),
         child:Text(fa('$cartCount'),style:const TextStyle(color:Colors.white,fontSize:9,fontWeight:FontWeight.bold)),
        )),
       ]),
      ),
     chaysaExitButton(context),
    ],
   ),
   body:tab==0?home():(showCart?cartPage():productList()),
  ));
 Widget home()=>ListView(padding:const EdgeInsets.all(16),children:[
  Row(mainAxisAlignment:MainAxisAlignment.center,children:[_calendarFace(),const SizedBox(width:16),_analogClock()]),
  const SizedBox(height:18),
  const Center(child: ChaysaLogo(height:76)),
  const SizedBox(height:8),
  Container(padding:const EdgeInsets.symmetric(horizontal:16,vertical:10),decoration:BoxDecoration(border:Border.all(color:gold.withOpacity(.7)),borderRadius:BorderRadius.circular(14),color:const Color(0xFFFFFCF4)),child:const Text('از عطر چای و دمنوش تا طعم دل‌نشین ادویه؛ چایسا فروشگاهی برای طعم‌های تازه و انتخابی آگاهانه است.',textAlign:TextAlign.center,style:TextStyle(fontSize:14,height:1.9,color:forest,fontWeight:FontWeight.w600))),
  const SizedBox(height:22),
  FilledButton.icon(onPressed:()=>openProducts(),icon:const Icon(Icons.shopping_bag_outlined),label:const Text('مشاهده محصولات')),
  const SizedBox(height:10),
  OutlinedButton.icon(onPressed:(){react('کدوم امکان رو با هم امتحان کنیم؟');setState(()=>showMore=!showMore);},icon:Icon(showMore?Icons.expand_less:Icons.expand_more),label:const Text('امکانات بیشتر')),
  AnimatedCrossFade(duration:const Duration(milliseconds:220),crossFadeState:showMore?CrossFadeState.showFirst:CrossFadeState.showSecond,firstChild:Column(children:[
   _more(Icons.card_giftcard,'دعوت دوستان',()=>push(const InvitePage())),
   _more(Icons.question_answer,'پرسش و پاسخ',()=>push(const QuestionPage())),
   _more(Icons.storefront,'درباره ما',()=>openSitePage('درباره ما',chaysaRoutes['درباره ما']!)),
   _more(Icons.ondemand_video,'ویدئوهای آموزشی',()=>push(const TutorialsPage())),
  ]),secondChild:const SizedBox.shrink()),
  const SizedBox(height:12),
  Align(alignment:Alignment.center,child:IconButton(tooltip:'موسیقی چایسا',onPressed:(){react('یه موسیقی دل‌نشین مهمونت کنم؟',animation:'Dance');push(const MusicPage());},icon:const Icon(Icons.music_note,color:gold,size:22))),
  const SizedBox(height:8),
  const SizedBox(height:18),
  const Center(child:Text('CHAYSA | چایسا',style:TextStyle(color:forest,fontWeight:FontWeight.bold)))
 ]);
 Widget _calendarFace()=>Container(width:116,height:116,decoration:BoxDecoration(shape:BoxShape.circle,color:forest,border:Border.all(color:gold,width:2),boxShadow:[BoxShadow(color:forest.withOpacity(.12),blurRadius:8)]),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Text('تقویم',style:TextStyle(color:Color(0xFFF0D58C),fontSize:11)),Text(jalaliDate(now),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:13)),const SizedBox(height:3),Text(fa('${now.year}/${now.month.toString().padLeft(2,'0')}/${now.day.toString().padLeft(2,'0')}'),style:const TextStyle(color:Colors.white70,fontSize:10))]));
 Widget _analogClock()=>SizedBox(width:116,height:116,child:CustomPaint(painter:ClockFacePainter(now)));
 Widget _more(IconData i,String t,VoidCallback f)=>Card(color:Colors.white,child:ListTile(leading:Icon(i,color:gold),title:Text(t),trailing:const Icon(Icons.chevron_left),onTap:(){debugPrint('CHAYSA_MORE_TAP:$t');final line=t=='دعوت دوستان'?'دوستات رو هم به چایسا دعوت می‌کنی؟':t=='پرسش و پاسخ'?'سؤالی داری؟ من گوش می‌دم!':t=='ویدئوهای آموزشی'?'بیا با هم بیشتر یاد بگیریم!':t=='موسیقی چایسا'?'یه موسیقی دل‌نشین گوش کنیم؟':'بیا بیشتر با چایسا آشنا شو!';react(line);f();}));
 Widget card(Product p)=>Padding(
  padding:const EdgeInsets.only(bottom:8),
  child:Card(
   color:Colors.white,
   elevation:0,
   child:ListTile(
    onTap:()=>addToCart(p),
    leading:CircleAvatar(
     backgroundColor:const Color(0xFFE5EADC),
     child:Text(p.category=='چای'?'🍵':p.category=='دمنوش'?'🌿':'🫙'),
    ),
    title:Text(p.name,style:const TextStyle(fontWeight:FontWeight.bold)),
    subtitle:Text('شناسه کالا: ${p.code}',style:const TextStyle(fontSize:11)),
    trailing:SizedBox(
     width:140,
     child:Row(
      mainAxisAlignment:MainAxisAlignment.spaceBetween,
      children:[
       Flexible(child:Text(fa(p.priceText),maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:forest,fontWeight:FontWeight.bold,fontSize:11))),
       IconButton(
        tooltip:'افزودن به سبد خرید',
        onPressed:()=>addToCart(p),
        icon:const Icon(Icons.add_shopping_cart,color:gold),
        iconSize:18,
        padding:EdgeInsets.zero,
        constraints:const BoxConstraints.tightFor(width:36,height:36),
       ),
      ],
     ),
    ),
   ),
  ),
 );
 Widget cartSummary()=>Container(
  padding:const EdgeInsets.symmetric(horizontal:14,vertical:10),
  decoration:BoxDecoration(color:Colors.white,border:Border(top:BorderSide(color:gold.withOpacity(.55)))),
  child:Row(children:[
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text('سبد خرید: ${fa('$cartCount')} قلم',style:const TextStyle(color:forest,fontWeight:FontWeight.bold)),
    Text('جمع: ${formatToman(cartTotal)} تومان',style:const TextStyle(color:muted,fontSize:12)),
   ])),
   FilledButton.icon(onPressed:()=>setState(()=>showCart=true),icon:const Icon(Icons.shopping_cart_outlined),label:const Text('مشاهده سبد')),
  ]),
 );
 Widget cartLine(Product p)=>Card(
  color:Colors.white,
  child:Padding(
   padding:const EdgeInsets.symmetric(horizontal:12,vertical:8),
   child:Row(children:[
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Text(p.name,style:const TextStyle(fontWeight:FontWeight.bold,color:forest)),
     Text('${fa(p.priceText)} · جمع: ${formatToman(p.price*(cart[p.code]??0))} تومان',style:const TextStyle(fontSize:11,color:muted)),
    ])),
    IconButton(tooltip:'کاهش تعداد',onPressed:()=>changeCartQuantity(p,-1),icon:const Icon(Icons.remove_circle_outline)),
    Text(fa('${cart[p.code]??0}'),style:const TextStyle(fontWeight:FontWeight.bold)),
    IconButton(tooltip:'افزایش تعداد',onPressed:()=>changeCartQuantity(p,1),icon:const Icon(Icons.add_circle_outline)),
   ]),
  ),
 );
 Widget cartPage(){
  final selected=products.where((p)=>cart.containsKey(p.code)).toList();
  return Column(children:[
   Expanded(child:selected.isEmpty
    ?const Center(child:Text('سبد خریدت هنوز خالیه. از محصولات، انتخابت رو اضافه کن.'))
    :ListView(padding:const EdgeInsets.all(14),children:selected.map(cartLine).toList())),
   if(selected.isNotEmpty)Padding(
    padding:const EdgeInsets.fromLTRB(14,8,14,14),
    child:Column(children:[
     Text('جمع کل: ${formatToman(cartTotal)} تومان',style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold,color:forest)),
     const SizedBox(height:10),
     SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:openOrderCheckout,icon:const Icon(Icons.receipt_long),label:const Text('ثبت سفارش در سایت چایسا'))),
     TextButton.icon(onPressed:clearCart,icon:const Icon(Icons.delete_outline),label:const Text('پاک کردن سبد خرید')),
     const Text('مشخصات خریدار، فاکتور نهایی و ارسال سفارش در سایت تکمیل می‌شود.',textAlign:TextAlign.center,style:TextStyle(fontSize:11,color:muted)),
    ]),
   ),
  ]);
 }
 Widget filters()=>SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:['همه','چای','دمنوش','ادویه'].map((v)=>Padding(padding:const EdgeInsets.only(left:6),child:ChoiceChip(label:Text(v),selected:category==v,onSelected:(_)=>setState(()=>category=v)))).toList()));
 Widget productList()=>Column(children:[
  Padding(
   padding:const EdgeInsets.all(15),
   child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Text('محصولات چایسا',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold,color:forest)),
    const Text('انتخاب کن؛ فاکتور نهایی در سایت تکمیل می‌شود.'),
    const SizedBox(height:10),
    filters(),
    Text('${fa('${visible.length}')} محصول · ${synced?'همگام با فروشگاه':'فهرست ذخیره‌شده'}',style:const TextStyle(fontSize:11,color:muted)),
   ]),
  ),
  Expanded(child:ListView(padding:const EdgeInsets.symmetric(horizontal:15),children:visible.map(card).toList())),
  if(cartCount>0)cartSummary(),
 ]);
 Widget searchPage()=>Column(children:[Padding(padding:const EdgeInsets.all(15),child:Column(children:[const Text('جست‌وجو در چایسا',style:TextStyle(fontSize:22,color:forest,fontWeight:FontWeight.bold)),TextField(onChanged:(v)=>setState(()=>query=v),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'نام محصول یا شناسه کالا')),const SizedBox(height:8),filters()])),Expanded(child:ListView(padding:const EdgeInsets.symmetric(horizontal:15),children:visible.isEmpty?[const Text('نتیجه‌ای پیدا نشد.')]:visible.map(card).toList()))]);

}


class ChaysaCompanionCard extends StatelessWidget{
 const ChaysaCompanionCard({super.key,required this.name,required this.message,required this.forward});
 final String name,message; final bool forward;
 @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:10),decoration:BoxDecoration(color:const Color(0xFFFFFCF4),borderRadius:BorderRadius.circular(22),border:Border.all(color:gold.withOpacity(.55)),boxShadow:[BoxShadow(color:forest.withOpacity(.06),blurRadius:12,offset:const Offset(0,4))]),child:Row(children:[Expanded(child:AnimatedSwitcher(duration:const Duration(milliseconds:180),child:Text(message,key:ValueKey(message),textAlign:TextAlign.center,style:const TextStyle(color:forest,fontSize:13,height:1.9,fontWeight:FontWeight.w600)))),const SizedBox(width:8),AnimatedSlide(offset:forward?const Offset(-.16,-.04):Offset.zero,duration:const Duration(milliseconds:220),curve:Curves.easeOutBack,child:AnimatedScale(scale:forward?1.12:1,duration:const Duration(milliseconds:220),curve:Curves.easeOutBack,child:ChaysaMascot(size:92,animationName:forward?'Happy':'Idle')))]));
}
class ChaysaMascot extends StatefulWidget{
 const ChaysaMascot({super.key,this.size=100,this.animationName='Idle',this.use3D=true});
 final double size;
 final String animationName;
 final bool use3D;
 @override State<ChaysaMascot> createState()=>_ChaysaMascotState();
}
class _ChaysaMascotState extends State<ChaysaMascot>{
 late final JavascriptChannel _readyChannel;
 WebViewController? _webController;
 Set<String> _availableAnimations=<String>{};
 bool _modelLoaded=false,_modelFailed=false;
 @override void initState(){
  super.initState();
  _readyChannel=JavascriptChannel('ChaysaModelReady',onMessageReceived:_handleModelReady);
 }
 @override void didUpdateWidget(covariant ChaysaMascot oldWidget){
  super.didUpdateWidget(oldWidget);
  if(_modelLoaded&&oldWidget.animationName!=widget.animationName)_playAnimation(widget.animationName);
 }
 void _handleModelReady(JavaScriptMessage message){
  try{
   final decoded=jsonDecode(message.message);
   if(decoded is! List<dynamic>)throw const FormatException('Invalid 3D animation list.');
   final animations=decoded.whereType<String>().toSet();
   final missing=chaysaCompanionAnimationNames.where((name)=>!animations.contains(name)).toList();
   if(missing.isNotEmpty)throw StateError('Missing 3D animation clips: ${missing.join(', ')}');
   if(!mounted)return;
   setState(()=>_availableAnimations=animations);
   setState(()=>_modelLoaded=true);
   _playAnimation(widget.animationName);
  }catch(error){_handleModelError(error.toString());}
 }
 void _playAnimation(String name){
  if(!_modelLoaded||_webController==null)return;
  final selected=_availableAnimations.contains(name)?name:'Idle';
  final loop=selected=='Idle'?'true':'false';
  final encoded=jsonEncode(selected);
  unawaited(_webController!.runJavaScript('''
(() => {
  const viewer = document.querySelector('model-viewer');
  if (!viewer) return;
  viewer.loop = $loop;
  viewer.animationName = $encoded;
  viewer.play();
})();
''').catchError((Object error){_handleModelError(error.toString());}));
 }
 void _handleModelError(String error){
  if(!mounted)return;
  debugPrint('CHAYSA_3D_COMPANION_ERROR:$error');
  setState(()=>_modelFailed=true);
 }
 Widget _painterFallback()=>SizedBox.square(
  dimension:widget.size,
  child:CustomPaint(painter:ChaysaMascotPainter(widget.animationName!='Idle')),
 );
 @override Widget build(BuildContext context){
  if(!widget.use3D||_modelFailed)return _painterFallback();
  return SizedBox.square(
   dimension:widget.size,
   child:Stack(
    fit:StackFit.expand,
    children:[
     if(!_modelLoaded)_painterFallback(),
     IgnorePointer(
      child:ModelViewer(
       src:chaysaCompanionAsset,
       backgroundColor:Colors.transparent,
       ar:false,
       cameraControls:false,
       disablePan:true,
       disableTap:true,
       disableZoom:true,
       autoPlay:true,
       animationName:'Idle',
       animationCrossfadeDuration:220,
       loading:Loading.eager,
       reveal:Reveal.auto,
       debugLogging:false,
       javascriptChannels:{_readyChannel},
       relatedJs:r'''
customElements.whenDefined('model-viewer').then(() => {
  const waitForViewer = () => {
    const viewer = document.querySelector('model-viewer');
    if (!viewer) {
      requestAnimationFrame(waitForViewer);
      return;
    }
    const reportReady = () => {
      viewer.loop = true;
      ChaysaModelReady.postMessage(JSON.stringify(viewer.availableAnimations || []));
    };
    if (viewer.loaded) {
      reportReady();
    } else {
      viewer.addEventListener('load', reportReady, { once: true });
    }
  };
  waitForViewer();
});
''',
       onWebViewCreated:(controller){_webController=controller;},
      ),
     ),
    ],
   ),
  );
 }
}
class ChaysaMascotPainter extends CustomPainter{
 ChaysaMascotPainter(this.surprised); final bool surprised;
 @override void paint(Canvas canvas,Size size){
  final w=size.width,h=size.height; final center=w*.49;
  final shadow=Paint()..color=forest.withOpacity(.13)..maskFilter=const MaskFilter.blur(BlurStyle.normal,5);
  canvas.drawOval(Rect.fromCenter(center:Offset(center,h*.88),width:w*.66,height:h*.10),shadow);
  final handle=Paint()..shader=const LinearGradient(colors:[Color(0xFFE8DDF2),Color(0xFFB9A0D8),Color(0xFFE8DDF2)]).createShader(Rect.fromLTWH(w*.66,h*.34,w*.27,h*.39))..style=PaintingStyle.stroke..strokeWidth=w*.085;
  canvas.drawOval(Rect.fromLTWH(w*.66,h*.36,w*.26,h*.36),handle);
  final armPaint=Paint()..color=const Color(0xFFD8B7A8)..strokeWidth=w*.055..strokeCap=StrokeCap.round;
  canvas.drawLine(Offset(w*.18,h*.56),Offset(w*.045,h*.65),armPaint);
  canvas.drawLine(Offset(w*.70,h*.56),Offset(w*.955,h*.64),armPaint);
  final palmPaint=Paint()..shader=const LinearGradient(colors:[Color(0xFFFFE9DF),Color(0xFFE5BFB1)]).createShader(Rect.fromLTWH(0,0,w,h));
  canvas.drawCircle(Offset(w*.045,h*.66),w*.052,palmPaint);
  canvas.drawCircle(Offset(w*.955,h*.65),w*.052,palmPaint);
  final body=RRect.fromRectAndRadius(Rect.fromLTWH(w*.13,h*.28,w*.62,h*.53),Radius.circular(w*.16));
  final cup=Paint()..shader=const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFFFFDF6),Color(0xFFE7D8B8),Color(0xFFB9A0D8)]).createShader(Rect.fromLTWH(w*.13,h*.28,w*.62,h*.53));
  canvas.drawRRect(body,cup);
  final rim=Paint()..color=const Color(0xFFB9A0D8)..style=PaintingStyle.stroke..strokeWidth=2;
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
  final saucer=Paint()..color=const Color(0xFFB9A0D8).withOpacity(.8);
  canvas.drawOval(Rect.fromCenter(center:Offset(center,h*.83),width:w*.72,height:h*.075),saucer);
  final legPaint=Paint()..color=const Color(0xFFB9A0D8)..strokeWidth=w*.055..strokeCap=StrokeCap.round;
  canvas.drawLine(Offset(w*.31,h*.78),Offset(w*.29,h*.90),legPaint);
  canvas.drawLine(Offset(w*.59,h*.78),Offset(w*.61,h*.90),legPaint);
  final shoePaint=Paint()..shader=const LinearGradient(colors:[Color(0xFFB9A0D8),Color(0xFF48213B)]).createShader(Rect.fromLTWH(0,h*.88,w,h*.12));
  canvas.drawOval(Rect.fromCenter(center:Offset(w*.24,h*.92),width:w*.17,height:h*.075),shoePaint);
  canvas.drawOval(Rect.fromCenter(center:Offset(w*.66,h*.92),width:w*.17,height:h*.075),shoePaint);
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

class ChaysaWebPage extends StatefulWidget {
  const ChaysaWebPage({super.key, required this.title, required this.url});
  final String title, url;
  @override State<ChaysaWebPage> createState() => _ChaysaWebPageState();
}
class _ChaysaWebPageState extends State<ChaysaWebPage> {
  late final WebViewController _controller;
  int _progress=0;
  bool _failed=false;
  bool _handoffFailed=false;
  @override void initState() {
    super.initState();
    _controller=WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress:(v){if(mounted)setState(()=>_progress=v);},
        onPageFinished:(url) async {
          try {
            await _controller.runJavaScript("""
              document.querySelectorAll('a[target="_blank"]').forEach(function(link) {
                link.target = '_self';
              });
              window.open = function(url) {
                if (url) window.location.href = url;
                return null;
              };
            """);
            final currentUri=Uri.tryParse(url);
            if(currentUri?.queryParameters.containsKey('chaysaAppCart')==true){
              final result=await _controller.runJavaScriptReturningResult(cartImportScript);
              final success=result==true||result.toString().toLowerCase().contains('true');
              if(!success&&mounted)setState(()=>_handoffFailed=true);
            }
          } catch (_) {
            if(Uri.tryParse(url)?.queryParameters.containsKey('chaysaAppCart')==true&&mounted){
              setState(()=>_handoffFailed=true);
            }
          }
        },
        onWebResourceError:(e){if(e.isForMainFrame==true&&mounted)setState(()=>_failed=true);},
      ))
      ..loadRequest(Uri.parse(widget.url));
  }
  Future<bool> _handleBack() async {
    if(await _controller.canGoBack()){await _controller.goBack();return false;}
    return true;
  }
  @override Widget build(BuildContext context)=>Directionality(
    textDirection:TextDirection.rtl,
    child:WillPopScope(onWillPop:_handleBack,child:Scaffold(
      appBar:AppBar(title:Text(widget.title),actions:[
        IconButton(tooltip:'صفحه اصلی اپ',onPressed:(){mainShellKey.currentState?.react('برگشتیم به چایسا.');Navigator.of(context).pop();},icon:const Icon(Icons.home_outlined)),
        IconButton(tooltip:'بارگذاری دوباره',onPressed:(){mainShellKey.currentState?.react('دوباره صفحه رو بارگذاری می‌کنم.');setState(()=>_failed=false);_controller.reload();},icon:const Icon(Icons.refresh)),
        chaysaExitButton(context),
      ]),
      body:Stack(children:[
        WebViewWidget(controller:_controller),
        if(_progress<100)Align(alignment:Alignment.topCenter,child:LinearProgressIndicator(value:_progress==0?null:_progress/100,minHeight:2,color:gold,backgroundColor:paper)),
        if(_handoffFailed&&!_failed)Center(child:Container(
          margin:const EdgeInsets.all(24),
          padding:const EdgeInsets.all(18),
          decoration:BoxDecoration(color:paper,borderRadius:BorderRadius.circular(16),border:Border.all(color:gold)),
          child:Column(mainAxisSize:MainAxisSize.min,children:[
            const Icon(Icons.warning_amber_rounded,size:38,color:forest),
            const SizedBox(height:10),
            const Text('انتقال خودکار اقلام به فاکتور سایت انجام نشد. برای جلوگیری از ثبت ناقص، محصولات را در سایت بررسی و دوباره انتخاب کن.',textAlign:TextAlign.center,style:TextStyle(height:1.8)),
            const SizedBox(height:10),
            FilledButton.icon(onPressed:(){setState(()=>_handoffFailed=false);_controller.reload();},icon:const Icon(Icons.refresh),label:const Text('تلاش دوباره')),
          ]),
        )),
        if(_failed)Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
          const Icon(Icons.wifi_off,size:42,color:forest),
          const SizedBox(height:12),
          const Text('این صفحه فعلاً بارگذاری نشد. اتصال اینترنت یا دسترسی سایت را بررسی کن.',textAlign:TextAlign.center,style:TextStyle(height:1.8)),
          const SizedBox(height:12),
          FilledButton.icon(onPressed:(){setState(()=>_failed=false);_controller.reload();},icon:const Icon(Icons.refresh),label:const Text('تلاش دوباره')),
        ]))),
      ]),
    )),
  );
}

class AboutPage extends StatelessWidget{const AboutPage({super.key});@override Widget build(BuildContext c)=>const InfoPage('درباره چایسا',['در حال حاضر فقط محصولات باکیفیت شرکت Taksoo در چایسا عرضه می‌شوند.']);}
class TutorialsPage extends StatelessWidget{const TutorialsPage({super.key});@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('ویدئوهای آموزشی چایسا'),actions:[chaysaExitButton(c)]),body:ListView(padding:const EdgeInsets.all(22),children:[const Text('این آموزش‌ها به شناخت بهتر محصولات و انتخاب آگاهانه کمک می‌کنند.',style:TextStyle(fontSize:16,height:2)),const SizedBox(height:14),Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:const Color(0xFFFFF8F5),borderRadius:BorderRadius.circular(14),border:Border.all(color:blush)),child:const Text('پیش از انتخاب و مصرف هر محصول، به شرایط جسمی، بیماری‌ها و حساسیت‌های احتمالی خود توجه کنید. در صورت داشتن بیماری یا مصرف دارو، برای اطمینان از مناسب‌بودن محصول با پزشک یا متخصص مشورت کنید.',style:TextStyle(fontSize:14,height:1.9))),const SizedBox(height:18),FilledButton.icon(onPressed:()=>Navigator.of(c, rootNavigator: true).push(MaterialPageRoute<void>(builder:(_)=>ChaysaWebPage(title:'ویدئوهای آموزشی',url:chaysaRoutes['ویدئوهای آموزشی']!))),icon:const Icon(Icons.open_in_new),label:const Text('مشاهده ویدئوهای آموزشی'))])));}
class InfoPage extends StatelessWidget{const InfoPage(this.title,this.lines,{super.key});final String title;final List<String> lines;@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:Text(title),actions:[chaysaExitButton(c)]),body:ListView(padding:const EdgeInsets.all(22),children:lines.map((s)=>Padding(padding:const EdgeInsets.only(bottom:14),child:Text(s,style:const TextStyle(fontSize:16,height:2)))).toList())));}

String musicEmbedUrl(String trackId)=>'https://suno.com/embed/$trackId';
class MusicPage extends StatefulWidget{const MusicPage({super.key,this.initial=0});final int initial;@override State<MusicPage> createState()=>_MusicPageState();}
class _MusicPageState extends State<MusicPage>{late int n;late WebViewController web;@override void initState(){super.initState();n=widget.initial;load();}void load(){web=WebViewController()..setJavaScriptMode(JavaScriptMode.unrestricted)..loadRequest(Uri.parse(musicEmbedUrl(tracks[n])));}void select(int v)=>setState((){n=(v+4)%4;load();mainShellKey.currentState?.react('آهنگ دیگه‌ای رو انتخاب کردم.',animation:'Dance');});@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:const Text('موسیقی چایسا'),actions:[chaysaExitButton(c)]),body:ListView(padding:const EdgeInsets.all(15),children:[const Text('چهار قطعهٔ موسیقی چایسا',style:TextStyle(fontSize:18,color:forest,fontWeight:FontWeight.bold)),const Text('پخش موسیقی فقط با انتخاب خودت آغاز می‌شود؛ دکمهٔ پخش را داخل پخش‌کننده لمس کن.',style:TextStyle(height:1.8,color:muted)),Container(height:180,margin:const EdgeInsets.symmetric(vertical:14),clipBehavior:Clip.antiAlias,decoration:BoxDecoration(borderRadius:BorderRadius.circular(12)),child:WebViewWidget(controller:web)),Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[IconButton(onPressed:()=>select(n-1),icon:const Icon(Icons.skip_previous)),Text('آهنگ ${fa('${n+1}')} از ۴'),IconButton(onPressed:()=>select(n+1),icon:const Icon(Icons.skip_next))]),...List.generate(4,(i)=>ListTile(title:Text('آهنگ ${fa('${i+1}')}'),leading:const Icon(Icons.music_note,color:gold),selected:i==n,onTap:()=>select(i)))])));}

class QuestionPage extends StatefulWidget {
  const QuestionPage({super.key});
  @override
  State<QuestionPage> createState() => _QuestionState();
}

class _QuestionState extends State<QuestionPage> {
  final q = TextEditingController();
  final first = TextEditingController();
  final last = TextEditingController();
  final telegram = TextEditingController();
  String status = '';
  bool busy = false;

  @override
  void dispose() {
    q.dispose();
    first.dispose();
    last.dispose();
    telegram.dispose();
    super.dispose();
  }

  Future<void> send() async {
    final error = validateQuestionForm(
      firstName: first.text,
      lastName: last.text,
      telegramUsername: telegram.text,
      question: q.text,
    );
    if (error != null) {
      setState(() => status = error);
      return;
    }

    mainShellKey.currentState?.react('دارم پرسشت رو می‌فرستم.',animation:'Talk');
    setState(() {
      busy = true;
      status = 'در حال ارسال...';
    });

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 8);
    try {
      final request = await client
          .postUrl(Uri.parse(questionApi))
          .timeout(const Duration(seconds: 8));
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode({
        'message':
            'درخواست جدید از اپلیکیشن چایسا\n\n'
            'نام و نام خانوادگی: ${first.text.trim()} ${last.text.trim()}\n'
            'آیدی تلگرام: @${telegram.text.trim()}\n\n'
            'متن پرسش:\n${q.text.trim()}',
      }));
      final response = await request
          .close()
          .timeout(const Duration(seconds: 12));
      final responseBody = await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 8));
      final decoded = jsonDecode(responseBody);
      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded is! Map ||
          decoded['ok'] != true) {
        throw const FormatException('Question submission was not accepted');
      }
      if (!mounted) return;
      setState(() {
        status =
            'پرسشت با موفقیت ثبت شد. همکاران چایسا از طریق تلگرام پاسخ می‌دن.';
        q.clear();
        telegram.clear();
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          status = 'ارسال ناموفق بود؛ اتصال اینترنت را بررسی کن و دوباره تلاش کن.';
        });
      }
    } finally {
      client.close(force: true);
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext c) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('پرسش از شما، پاسخ از ما'), actions: [chaysaExitButton(c)]),
          body: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Text(
                'سؤال، ابهام یا پیشنهادت رو برامون بنویس. همکاران چایسا بررسی می‌کنن و پاسخ رو در تلگرام می‌فرستن.',
                style: TextStyle(height: 1.9),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: first,
                maxLength: 60,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'نام *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: last,
                maxLength: 60,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'نام خانوادگی *'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFECE4),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      '@',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: forest,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: telegram,
                      maxLength: 32,
                      autocorrect: false,
                      textCapitalization: TextCapitalization.none,
                      decoration: const InputDecoration(
                        labelText: 'آیدی تلگرام *',
                        hintText: 'username',
                        helperText: 'بدون علامت @ وارد کن',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: q,
                maxLength: 2000,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'متن پرسش *',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'ارسال لینک، توهین، تهدید یا تبلیغات ناخواسته مجاز نیست. اطلاعات شما فقط برای پاسخ‌گویی به همین درخواست استفاده می‌شه.',
                style: TextStyle(fontSize: 12, color: muted, height: 1.8),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: busy ? null : send,
                child: Text(busy ? 'در حال ارسال...' : 'ارسال پرسش'),
              ),
              if (status.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    status,
                    textAlign: TextAlign.center,
                    style: const TextStyle(height: 1.8),
                  ),
                ),
            ],
          ),
        ),
      );
}

const inviteLabels = <String, String>{
  'luxury': 'لوکس و رسمی',
  'friendly': 'صمیمی و دوستانه',
  'art': 'هنری و شاعرانه',
  'religious': 'مذهبی و معنوی',
  'mystic': 'عارفانه و تأمل‌برانگیز',
  'humor': 'طنز و شوخ‌طبعانه',
};

class _InviteRecipient {
  final name = TextEditingController();
  final surname = TextEditingController();
  final title = TextEditingController();

  void dispose() {
    name.dispose();
    surname.dispose();
    title.dispose();
  }
}

class InvitePage extends StatefulWidget {
  const InvitePage({super.key});
  @override
  State<InvitePage> createState() => _InviteState();
}

class _InviteState extends State<InvitePage> {
  final List<_InviteRecipient> recipients = [_InviteRecipient()];
  String style = 'luxury';
  String status = '';

  @override
  void dispose() {
    for (final recipient in recipients) {
      recipient.dispose();
    }
    super.dispose();
  }

  String _fullName(_InviteRecipient recipient) {
    return [
      recipient.name.text.trim(),
      recipient.surname.text.trim(),
    ].where((part) => part.isNotEmpty).join(' ');
  }

  String _linkFor(_InviteRecipient recipient) => buildInvitationUrl(
        name: recipient.name.text,
        surname: recipient.surname.text,
        title: recipient.title.text,
        style: style,
      );

  void _addRecipient() {
    if (recipients.length >= 20) {
      setState(() => status = 'در هر نوبت حداکثر ۲۰ مخاطب می‌توانی اضافه کنی.');
      return;
    }
    setState(() {
      recipients.add(_InviteRecipient());
      status = '';
    });
    mainShellKey.currentState?.react('یک دوست دیگه هم به دعوت‌نامه اضافه شد.',animation:'Happy');
  }

  void _removeRecipient(int index) {
    if (recipients.length <= 1) return;
    final removed = recipients.removeAt(index);
    removed.dispose();
    setState(() => status = '');
    mainShellKey.currentState?.react('این مخاطب از فهرست دعوت حذف شد.',animation:'Point');
  }

  Future<void> _shareRecipient(int index) async {
    final recipient = recipients[index];
    if (recipient.name.text.trim().isEmpty) {
      setState(() => status = 'نام هر مخاطب برای ساخت دعوت‌نامه الزامی است.');
      return;
    }
    final fullName = _fullName(recipient);
    final link = _linkFor(recipient);
    mainShellKey.currentState?.react('دعوت‌نامهٔ $fullName آمادهٔ فرستادنه.');
    try {
      await SharePlus.instance.share(
        ShareParams(
          subject: 'دعوت‌نامه اختصاصی چایسا',
          text: 'سلام ${fullName}، دعوت‌نامه اختصاصی چایسا برای تو آماده شده:\n${link}',
        ),
      );
      if (mounted) {
        setState(() => status = 'دعوت‌نامه برای ${fullName} آمادهٔ اشتراک‌گذاری است.');
      }
    } catch (_) {
      if (mounted) {
        setState(() => status = 'اشتراک‌گذاری در این دستگاه در دسترس نیست؛ لینک را پیش‌نمایش یا کپی کن.');
      }
    }
  }

  void _previewRecipient(int index) {
    final recipient = recipients[index];
    if (recipient.name.text.trim().isEmpty) {
      setState(() => status = 'ابتدا نام مخاطب را وارد کن.');
      return;
    }
    final fullName = _fullName(recipient);
    mainShellKey.currentState?.react('ببینیم دعوت‌نامهٔ $fullName چه شکلی شده.');
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => ChaysaWebPage(
          title: 'دعوت‌نامه برای ${fullName}',
          url: _linkFor(recipient),
        ),
      ),
    );
  }

  Future<void> _copyAllLinks() async {
    final valid = recipients
        .where((recipient) => recipient.name.text.trim().isNotEmpty)
        .toList();
    if (valid.isEmpty) {
      setState(() => status = 'ابتدا نام دست‌کم یک مخاطب را وارد کن.');
      return;
    }
    final text = valid.map((recipient) {
      final fullName = _fullName(recipient);
      return 'برای ${fullName}:\n${_linkFor(recipient)}';
    }).join('\n\n');
    await Clipboard.setData(ClipboardData(text: text));
    mainShellKey.currentState?.react('لینک‌های دعوت کپی شدن.',animation:'Happy');
    if (mounted) {
      setState(() => status = 'لینک دعوت‌نامه‌های ${valid.length} مخاطب کپی شد.');
    }
  }

  Widget _recipientCard(int index) {
    final recipient = recipients[index];
    final hasName = recipient.name.text.trim().isNotEmpty;
    final fullName = _fullName(recipient);
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'مخاطب ${fa('${index + 1}') }',
                    style: const TextStyle(color: forest, fontWeight: FontWeight.bold),
                  ),
                ),
                if (recipients.length > 1)
                  IconButton(
                    tooltip: 'حذف مخاطب',
                    onPressed: () => _removeRecipient(index),
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
            TextField(
              controller: recipient.name,
              maxLength: 60,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: 'نام مخاطب *'),
            ),
            TextField(
              controller: recipient.surname,
              maxLength: 60,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: 'نام خانوادگی'),
            ),
            TextField(
              controller: recipient.title,
              maxLength: 40,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: 'خطاب دلخواه'),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                OutlinedButton.icon(
                  onPressed: hasName ? () => _previewRecipient(index) : null,
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('پیش‌نمایش دعوت‌نامه'),
                ),
                FilledButton.icon(
                  onPressed: hasName ? () => _shareRecipient(index) : null,
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('اشتراک‌گذاری'),
                ),
              ],
            ),
            if (hasName)
              SelectableText(
                _linkFor(recipient),
                style: const TextStyle(fontSize: 11, color: muted),
              ),
            if (fullName.isEmpty)
              const Text(
                'برای ساخت پیوند اختصاصی، نام مخاطب را وارد کن.',
                style: TextStyle(fontSize: 11, color: muted),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext c) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('دعوت دوستان'), actions: [chaysaExitButton(c)]),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'برای چند نفر دعوت‌نامهٔ جداگانه بساز. ظاهر و متن نهایی از صفحهٔ رسمی دعوت‌نامهٔ چایسا نمایش داده می‌شود؛ در اینجا فقط اطلاعات مخاطبان را وارد می‌کنی.',
                style: TextStyle(height: 1.9),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: style,
                items: inviteLabels.entries
                    .map((entry) => DropdownMenuItem<String>(
                          value: entry.key,
                          child: Text(entry.value),
                        ))
                    .toList(),
                onChanged: (value) => setState(() => style = value ?? 'luxury'),
                decoration: const InputDecoration(labelText: 'سبک دعوت‌نامه'),
              ),
              const SizedBox(height: 14),
              ...List.generate(recipients.length, _recipientCard),
              OutlinedButton.icon(
                onPressed: _addRecipient,
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('افزودن مخاطب دیگر'),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _copyAllLinks,
                icon: const Icon(Icons.copy_all_outlined),
                label: const Text('کپی همهٔ لینک‌های دعوت'),
              ),
              if (status.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(status, textAlign: TextAlign.center, style: const TextStyle(height: 1.8)),
                ),
              const SizedBox(height: 12),
              const Text(
                'اشتراک‌گذاری از پنجرهٔ استاندارد اندروید انجام می‌شود و برنامه‌های قابل انتخاب به برنامه‌های نصب‌شده روی دستگاه بستگی دارند.',
                style: TextStyle(fontSize: 11, color: muted, height: 1.8),
              ),
            ],
          ),
        ),
      );
}

class ExitPage extends StatelessWidget{const ExitPage({super.key});@override Widget build(BuildContext c)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(backgroundColor:forest,body:Center(child:Container(margin:const EdgeInsets.all(22),padding:const EdgeInsets.all(28),decoration:BoxDecoration(border:Border.all(color:gold),borderRadius:BorderRadius.circular(25)),child:Column(mainAxisSize:MainAxisSize.min,children:[const ChaysaLogo(height:64, light:true),const SizedBox(height:20),const Text('فعلاً خداحافظ 😢',style:TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.bold)),const Text('... ولی قول بده زود برگردی 🙏',style:TextStyle(color:Color(0xFFF4A6A8),fontSize:19)),const SizedBox(height:20),OutlinedButton(onPressed:()=>SystemNavigator.pop(),style:OutlinedButton.styleFrom(foregroundColor:gold,side:const BorderSide(color:gold)),child:const Text('خدا به همراهت'))])))));}
