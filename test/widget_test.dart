import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_counter/main.dart';

void main() {
  testWidgets('PDF Counter app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PDFCounterApp());

    // Verify that the app title is displayed
    expect(find.text('PDF'), findsOneWidget);
  });
}
