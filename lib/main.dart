import 'package:flutter/material.dart';
import 'helpers/session.dart';
import 'services/auth_service.dart';
import 'services/session.dart' as app_session;
import 'ui/bottom_navigation.dart';
import 'ui/form/status_booking_page.dart';
import 'ui/home/chat_page.dart';
import 'ui/home/home_page.dart';
import 'ui/pencarian/pencarian_page.dart';
import 'ui/rencana_page.dart';
import 'ui/tabungan_pages.dart';
import 'ui/user_page.dart';
import 'ui/vendor/vendor_home_page.dart';
import 'ui/welcome_page.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final loggedIn = await app_session.Session.isLoggedIn();
  Session.isLoggedIn = loggedIn;

  var isVendor = false;
  if (loggedIn) {
    try {
      isVendor = await AuthService.currentRole() == 'vendor';
    } catch (_) {}
    try {
      if (!isVendor) await AuthService.syncActivePlan();
    } catch (_) {
      // Tetap lanjut membuka aplikasi meski server sedang offline
    }
  }

  runApp(MyApp(isLoggedIn: loggedIn, isVendor: isVendor));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.isLoggedIn = false, this.isVendor = false});

  final bool isLoggedIn;
  final bool isVendor;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      title: 'wedding+',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Montserrat'),
      home: isLoggedIn
          ? (isVendor ? const VendorHomePage() : const HomePage())
          : const WelcomePage(),
      routes: {
        AppRoutes.home: (context) =>
            isVendor ? const VendorHomePage() : const HomePage(),
        AppRoutes.pencarian: (context) => const PencarianPage(),
        AppRoutes.tabungan: (context) => const TabunganPage(),
        AppRoutes.user: (context) => const UserPage(),
        AppRoutes.chat: (context) => const ChatPage(),
        AppRoutes.rencana: (context) => const RencanaPage(),
        AppRoutes.statusBooking: (context) => const StatusBookingPage(),
      },
    );
  }
}