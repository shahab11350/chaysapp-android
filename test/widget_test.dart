import 'package:flutter_test/flutter_test.dart';
import 'package:chaysapp/main.dart';

void main() {
  group('CHAYSA website routes', () {
    test('all published website sections are reachable from the app menu', () {
      expect(chaysaRoutes.keys, containsAll([
        'خانه',
        'محصولات',
        'مشاور سلامت',
        'راهنمای خرید و خدمات',
        'پرسش و پاسخ',
        'ویدئوهای آموزشی',
        'دعوت دوستان',
        'درباره چایسا',
        'موسیقی چایسا',
        'خروج از فروشگاه',
      ]));
    });

    test('menu routes resolve against the official website origin', () {
      expect(chaysaRouteUri('').toString(), chaysaSite);
      expect(chaysaRouteUri('products.html').toString(),
          'https://chaysa.up.railway.app/products.html');
      expect(chaysaRouteUri('health-advisor.html').toString(),
          'https://chaysa.up.railway.app/health-advisor.html');
      expect(chaysaRouteUri('questions.html').toString(),
          'https://chaysa.up.railway.app/questions.html');
      expect(chaysaRouteUri('#about').toString(),
          'https://chaysa.up.railway.app/#about');
      expect(chaysaRouteUri('').toString(), chaysaSite);
    });

    test('only HTTPS navigation remains inside the app WebView', () {
      expect(isWebScheme(Uri.parse('https://chaysa.up.railway.app/')), isTrue);
      expect(isWebScheme(Uri.parse('http://example.com')), isFalse);
      expect(isWebScheme(Uri.parse('tel:+989000000000')), isFalse);
    });
  });
}
