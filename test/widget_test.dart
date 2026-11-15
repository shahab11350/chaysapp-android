import 'package:flutter_test/flutter_test.dart';
import 'package:chaysapp/main.dart';

void main() {
  test('the app opens the CHAYSA website as its single content source', () {
    expect(chaysaSite, 'https://chaysa.up.railway.app/');
  });
}
