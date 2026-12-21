import 'package:flutter_test/flutter_test.dart';
import 'package:siirhane/app.dart';

void main() {
  testWidgets('PoetryApp oluşturulabiliyor', (WidgetTester tester) async {
    await tester.pumpWidget(const PoetryApp());
    await tester.pump();

    expect(find.byType(PoetryApp), findsOneWidget);
  });
}