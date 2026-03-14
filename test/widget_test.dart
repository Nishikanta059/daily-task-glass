import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:untitled/main.dart';
import 'package:untitled/providers/task_provider.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => TaskProvider()),
        ],
        child: const DailyTaskGlassApp(),
      ),
    );

    // Verify the app title exists
    expect(find.text('Daily Task Glass'), findsOneWidget);
  });
}
