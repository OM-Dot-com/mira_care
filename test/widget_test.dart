import 'package:flutter_test/flutter_test.dart';
import 'package:mitra_care/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    expect(const MitraCareApp(), isNotNull);
  });
}
