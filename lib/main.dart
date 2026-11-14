import 'package:flutter/material.dart';

void main() {
  runApp(const ChaysaApp());
}

const Color cream = Color(0xFFFFF8EA);
const Color leafGreen = Color(0xFF579B70);
const Color pistachio = Color(0xFF8BCB88);
const Color sunny = Color(0xFFF6C85F);
const Color coral = Color(0xFFF5A6A6);
const Color sky = Color(0xFF8ECFE0);
const Color ink = Color(0xFF49382C);

class ChaysaApp extends StatelessWidget {
  const ChaysaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'چایساپ',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: leafGreen,
          primary: leafGreen,
          surface: cream,
        ),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: cream,
          foregroundColor: ink,
          centerTitle: false,
          elevation: 0,
        ),
      ),
      home: const MainShell(),
    );
  }
}

class Product {
  const Product({
    required this.name,
    required this.category,
    required this.description,
    required this.priceLabel,
    required this.color,
    required this.symbol,
  });

  final String name;
  final String category;
  final String description;
  final String priceLabel;
  final Color color;
  final String symbol;
}

const List<String> categories = [
  'همه',
  'چای و دمنوش',
  'خوراکی',
  'لوازم پذیرایی',
  'هدیه',
];

const List<Product> sampleProducts = [
  Product(
    name: 'چای بهاره',
    category: 'چای و دمنوش',
    description: 'چای خوش‌عطر برای لحظه‌های آرام روز. این مورد فعلاً نمونه نمایشی است.',
    priceLabel: 'اطلاعات قیمت به‌زودی',
    color: pistachio,
    symbol: '🍃',
  ),
  Product(
    name: 'دمنوش گل‌گاوزبان',
    category: 'چای و دمنوش',
    description: 'یک انتخاب خوش‌رنگ و دلنشین برای عصرهای آرام. این مورد فعلاً نمونه نمایشی است.',
    priceLabel: 'اطلاعات قیمت به‌زودی',
    color: coral,
    symbol: '🌺',
  ),
  Product(
    name: 'بیسکویت کره‌ای',
    category: 'خوراکی',
    description: 'همراهی شیرین برای یک فنجان چای. این مورد فعلاً نمونه نمایشی است.',
    priceLabel: 'اطلاعات قیمت به‌زودی',
    color: sunny,
    symbol: '🍪',
  ),
  Product(
    name: 'فنجان پذیرایی',
    category: 'لوازم پذیرایی',
    description: 'برای زیباتر کردن لحظه‌های پذیرایی. این مورد فعلاً نمونه نمایشی است.',
    priceLabel: 'اطلاعات قیمت به‌زودی',
    color: sky,
    symbol: '☕',
  ),
];

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selectedTab = 0;
  String selectedCategory = 'همه';
  String searchText = '';

  List<Product> get visibleProducts {
    return sampleProducts.where((product) {
      final matchesCategory =
          selectedCategory == 'همه' || product.category == selectedCategory;
      final query = searchText.trim();
      final matchesSearch = query.isEmpty ||
          product.name.contains(query) ||
          product.category.contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  void openProduct(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailsPage(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _homePage(),
      _categoriesPage(),
      _searchPage(),
      _morePage(),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const BrandMark(),
          actions: [
            IconButton(
              tooltip: 'جست‌وجو',
              onPressed: () => setState(() => selectedTab = 2),
              icon: const Icon(Icons.search_rounded),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: IndexedStack(
          index: selectedTab,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedTab,
          onDestinationSelected: (index) {
            setState(() => selectedTab = index);
          },
          backgroundColor: Colors.white,
          indicatorColor: pistachio.withValues(alpha: 0.35),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'خانه',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_rounded),
              label: 'دسته‌ها',
            ),
            NavigationDestination(
              icon: Icon(Icons.search_rounded),
              label: 'جست‌وجو',
            ),
            NavigationDestination(
              icon: Icon(Icons.more_horiz_rounded),
              label: 'بیشتر',
            ),
          ],
        ),
      ),
    );
  }

  Widget _homePage() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFFFFE7A8), Color(0xFFFFF0D5)],
            ),
            borderRadius: BorderRadius.circular(26),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'یک فنجان حالِ خوب',
                style: TextStyle(
                  color: ink,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'فروشگاهی برای طعم‌های تازه',
                style: TextStyle(color: ink, fontSize: 15),
              ),
              SizedBox(height: 18),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('🍵', style: TextStyle(fontSize: 52)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _sectionHeading('دسته‌بندی‌ها', onTap: () {
          setState(() => selectedTab = 1);
        }),
        const SizedBox(height: 12),
        SizedBox(
          height: 104,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length - 1,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final category = categories[index + 1];
              final colors = [pistachio, coral, sky, sunny];
              final symbols = ['🍃', '🍯', '☕', '🎁'];
              return _CategoryTile(
                title: category,
                color: colors[index],
                symbol: symbols[index],
                onTap: () {
                  setState(() {
                    selectedCategory = category;
                    selectedTab = 1;
                  });
                },
              );
            },
          ),
        ),
        const SizedBox(height: 24),
        _sectionHeading('پیشنهادهای چایسا', onTap: () {
          setState(() => selectedTab = 1);
        }),
        const SizedBox(height: 12),
        ...sampleProducts.take(3).map(
              (product) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ProductTile(
                  product: product,
                  onTap: () => openProduct(product),
                ),
              ),
            ),
        const SizedBox(height: 8),
        const _Notice(
          text: 'این نسخه، نمونه اولیه برای بررسی ظاهر و مسیرهای اپ است؛ محصولات و قیمت‌ها هنوز به فروشگاه واقعی متصل نیستند.',
        ),
      ],
    );
  }

  Widget _categoriesPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'دسته‌بندی محصولات',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: ink),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: categories.map((category) {
            final selected = selectedCategory == category;
            return ChoiceChip(
              label: Text(category),
              selected: selected,
              onSelected: (_) => setState(() => selectedCategory = category),
              selectedColor: pistachio,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: ink,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        ...visibleProducts.map(
          (product) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ProductTile(
              product: product,
              onTap: () => openProduct(product),
            ),
          ),
        ),
        if (visibleProducts.isEmpty)
          const _Notice(text: 'در این دسته هنوز محصولی برای نمایش نداریم.'),
      ],
    );
  }

  Widget _searchPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'جست‌وجو در چایسا',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: ink),
        ),
        const SizedBox(height: 14),
        TextField(
          onChanged: (value) => setState(() => searchText = value),
          decoration: InputDecoration(
            hintText: 'نام محصول یا دسته‌بندی را بنویسید',
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...visibleProducts.map(
          (product) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ProductTile(
              product: product,
              onTap: () => openProduct(product),
            ),
          ),
        ),
        if (visibleProducts.isEmpty)
          const _Notice(text: 'نتیجه‌ای پیدا نشد. عبارت دیگری را امتحان کنید.'),
      ],
    );
  }

  Widget _morePage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'بیشتر درباره چایسا',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: ink),
        ),
        const SizedBox(height: 14),
        _MoreTile(
          icon: Icons.storefront_outlined,
          title: 'درباره چایسا',
          subtitle: 'آشنایی با فروشگاه و داستان ما',
          onTap: () => _showInfo('درباره چایسا',
              'چایسا؛ فروشگاهی برای طعم‌های تازه. متن معرفی نهایی در مرحله اتصال محتوای واقعی اضافه می‌شود.'),
        ),
        _MoreTile(
          icon: Icons.question_answer_outlined,
          title: 'پرسش و پاسخ',
          subtitle: 'پاسخ پرسش‌های شما',
          onTap: () => _showInfo('پرسش و پاسخ',
              'بخش پرسش و پاسخ در این نسخه نمایشی است و در مرحله بعد به سامانه پاسخ‌گویی متصل می‌شود.'),
        ),
        _MoreTile(
          icon: Icons.card_giftcard_outlined,
          title: 'دعوت دوستان',
          subtitle: 'چایسا را به دوستانتان معرفی کنید',
          onTap: () => _showInfo('دعوت دوستان',
              'امکان ساخت و اشتراک‌گذاری دعوت‌نامه در نسخه بعدی فعال خواهد شد.'),
        ),
        _MoreTile(
          icon: Icons.support_agent_rounded,
          title: 'راه‌های ارتباطی',
          subtitle: 'ارتباط با تیم چایسا',
          onTap: () => _showInfo('راه‌های ارتباطی',
              'اطلاعات تماس رسمی پس از دریافت نشانی‌های تأییدشده اضافه می‌شود.'),
        ),
        const SizedBox(height: 12),
        const _Notice(
          text: 'ثبت سفارش و پرداخت همچنان در سایت فروشگاه انجام می‌شود. اتصال دکمه سفارش به صفحه محصول، پس از دریافت نشانی‌های واقعی انجام خواهد شد.',
        ),
      ],
    );
  }

  Widget _sectionHeading(String title, {required VoidCallback onTap}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
        ),
        TextButton(onPressed: onTap, child: const Text('مشاهده همه')),
      ],
    );
  }

  void _showInfo(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('متوجه شدم'),
          ),
        ],
      ),
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.spa_rounded, color: leafGreen, size: 27),
        SizedBox(width: 7),
        Text(
          'CHAYSA',
          style: TextStyle(
            color: ink,
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.1,
          ),
        ),
        SizedBox(width: 7),
        Text(
          'چایساپ',
          style: TextStyle(
            color: leafGreen,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.title,
    required this.color,
    required this.symbol,
    required this.onTap,
  });

  final String title;
  final Color color;
  final String symbol;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        width: 132,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.42),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(symbol, style: const TextStyle(fontSize: 25)),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductTile extends StatelessWidget {
  const ProductTile({super.key, required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 76,
                height: 76,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: product.color.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(product.symbol, style: const TextStyle(fontSize: 34)),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      product.category,
                      style: TextStyle(color: ink.withValues(alpha: 0.65)),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      product.priceLabel,
                      style: const TextStyle(
                        color: leafGreen,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left_rounded, color: leafGreen),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductDetailsPage extends StatelessWidget {
  const ProductDetailsPage({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('جزئیات محصول')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              height: 210,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: product.color.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Text(product.symbol, style: const TextStyle(fontSize: 88)),
            ),
            const SizedBox(height: 22),
            Text(
              product.name,
              style: const TextStyle(
                color: ink,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(product.category, style: const TextStyle(color: leafGreen)),
            const SizedBox(height: 16),
            Text(
              product.description,
              style: const TextStyle(color: ink, fontSize: 16, height: 1.8),
            ),
            const SizedBox(height: 18),
            const _Notice(
              text: 'این محصول نمونه است. قیمت، موجودی و تصویر واقعی هنوز از فروشگاه دریافت نمی‌شود.',
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: null,
              icon: const Icon(Icons.shopping_bag_outlined),
              label: const Text('سفارش محصول در سایت — به‌زودی'),
              style: FilledButton.styleFrom(
                backgroundColor: leafGreen,
                disabledBackgroundColor: leafGreen.withValues(alpha: 0.45),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: pistachio.withValues(alpha: 0.35),
          foregroundColor: leafGreen,
          child: Icon(icon),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_left_rounded),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: sky.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: const TextStyle(color: ink, height: 1.7, fontSize: 12),
      ),
    );
  }
}
