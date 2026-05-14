// Smoke test — verifies the app widget tree renders without crashing.
// Run with:  flutter test

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutterapp/main.dart';
import 'package:flutterapp/providers/auth_provider.dart';
import 'package:flutterapp/providers/event_provider.dart';
import 'package:flutterapp/providers/order_provider.dart';
import 'package:flutterapp/providers/ticket_provider.dart';

void main() {
  testWidgets('App renders EventenyApp on startup', (WidgetTester tester) async {
    // Provide an empty in-memory store so FlutterSecureStorage
    // does not hit the real Keychain / Keystore during tests.
    FlutterSecureStorage.setMockInitialValues({});

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => EventProvider()),
          ChangeNotifierProvider(create: (_) => TicketProvider()),
          ChangeNotifierProvider(create: (_) => OrderProvider()),
        ],
        child: const EventenyApp(),
      ),
    );

    // Allow initState callbacks and the async initialize() call to run.
    await tester.pump();

    expect(find.byType(EventenyApp), findsOneWidget);
  });
}
