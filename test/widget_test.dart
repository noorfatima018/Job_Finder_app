import 'package:flutter_test/flutter_test.dart';
import 'package:job_finder_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // The default template used MyApp, but this project uses JobFinderApp.
    await tester.pumpWidget(const JobFinderApp());

    // Basic check to see if the widget is present.
    expect(find.byType(JobFinderApp), findsOneWidget);
  });
}
