import 'package:flutter_test/flutter_test.dart';
import 'package:chaysapp/main.dart';

void main() {
  test('the app uses the approved CHAYSA website as its route base', () {
    expect(chaysaSite, 'https://chaysa.up.railway.app/');
  });

  test('each app action opens its matching website route', () {
    expect(chaysaRoutes['خانه سایت'], chaysaSite);
    expect(chaysaRoutes['محصولات'], chaysaSite + 'products.html');
    expect(chaysaRoutes['دعوت‌نامه'], chaysaSite + 'invitation.html');
    expect(chaysaRoutes['پرسش و پاسخ'], chaysaSite + '#questions');
    expect(chaysaRoutes['درباره ما'], chaysaSite + '#about');
    expect(chaysaRoutes['آموزش‌ها'], chaysaSite + 'tutorials.html');
    expect(chaysaRoutes['موسیقی'], chaysaSite + '#chaysaMusicPlayer');
    expect(chaysaRoutes['خروج'], chaysaSite + 'exit.html');
  });
}
