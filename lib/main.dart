import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:provider/provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    hide ChangeNotifierProvider, Provider, Consumer;

import 'core/providers/admin_order_provider.dart';
import 'core/providers/appointment_provider.dart';
import 'core/providers/cart_provider.dart';
import 'core/providers/checkout_provider.dart';
import 'core/providers/favorite_provider.dart';
import 'core/providers/health_provider.dart';
import 'core/providers/order_provider.dart';
import 'core/providers/payment_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/utils/api_client.dart';
import 'core/utils/ckb_localizations.dart';
import 'features/admin/admin_dashboard_shell.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/onboarding_screen.dart';
import 'features/auth/splash_screen.dart';
import 'features/home/main_shell.dart';

/// Lets code without a BuildContext (notably [ApiClient]) drive navigation.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  // A rejected token used to fail silently on every subsequent call. Now it
  // tears the session down and returns the user to login.
  ApiClient.onUnauthorized = () {
    appNavigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AppFlow(startAtLogin: true)),
      (route) => false,
    );
  };

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(
    ProviderScope(
      child: EasyLocalization(
        supportedLocales: const [Locale('ckb'), Locale('ar'), Locale('en')],
        path: 'assets/translations',
        // Kurdish is the app's primary language, so an untranslated key falls
        // back to Kurdish rather than dropping the user into English.
        fallbackLocale: const Locale('ckb'),
        startLocale: const Locale('ckb'),
        child: const DrRoomApp(),
      ),
    ),
  );
}

class DrRoomApp extends StatelessWidget {
  const DrRoomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => CheckoutProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider(create: (_) => HealthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => AdminOrderProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => AppointmentProvider()),
      ],
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: ThemeProvider().themeModeNotifier,
        builder: (context, themeMode, child) {
          return MaterialApp(
            navigatorKey: appNavigatorKey,
            title: 'DrRoom',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            localizationsDelegates: [
              ...context.localizationDelegates,
              const CkbMaterialLocalizations(),
              const CkbWidgetLocalizations(),
              const CkbCupertinoLocalizations(),
            ],
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            // 'ckb' is not a locale Flutter's own delegates know about, so the
            // text direction it would infer is unreliable. Pin it explicitly
            // from the active locale instead.
            builder: (context, child) => Directionality(
              textDirection: _directionFor(context.locale),
              child: child ?? const SizedBox.shrink(),
            ),
            home: const AppFlow(),
          );
        },
      ),
    );
  }
}

/// Kurdish and Arabic are right-to-left; English is the only LTR locale here.
TextDirection _directionFor(Locale locale) {
  return locale.languageCode == 'en' ? TextDirection.ltr : TextDirection.rtl;
}

/// Splash → Onboarding (first run only) → Login → Home, or straight to the
/// admin dashboard when the stored role says so.
class AppFlow extends StatefulWidget {
  const AppFlow({super.key, this.startAtLogin = false});

  final bool startAtLogin;

  @override
  State<AppFlow> createState() => AppFlowState();
}

class AppFlowState extends State<AppFlow> {
  _FlowState _state = _FlowState.splash;

  @override
  void initState() {
    super.initState();
    if (widget.startAtLogin) _state = _FlowState.login;
  }

  void _goTo(_FlowState state) => setState(() => _state = state);

  /// The OTP screen is pushed on top of this flow, so it has to come off the
  /// stack before the flow swaps to the shell underneath it.
  void _enterApp(String role) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    _goTo(role == 'admin' ? _FlowState.admin : _FlowState.home);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) =>
          FadeTransition(opacity: animation, child: child),
      child: _buildScreen(),
    );
  }

  Widget _buildScreen() {
    switch (_state) {
      case _FlowState.splash:
        return SplashScreen(
          key: const ValueKey('splash'),
          onFinished: (isLoggedIn, role, isFirstTime) {
            if (isFirstTime) {
              _goTo(_FlowState.onboarding);
            } else if (isLoggedIn) {
              _goTo(role == 'admin' ? _FlowState.admin : _FlowState.home);
            } else {
              _goTo(_FlowState.login);
            }
          },
        );

      case _FlowState.onboarding:
        return OnboardingScreen(
          key: const ValueKey('onboarding'),
          onFinished: () => _goTo(_FlowState.login),
        );

      case _FlowState.login:
        return LoginScreen(
          key: const ValueKey('login'),
          onLoggedIn: _enterApp,
        );

      case _FlowState.home:
        return MainShell(
          key: const ValueKey('home'),
          onLoggedOut: () => _goTo(_FlowState.login),
        );

      case _FlowState.admin:
        return const AdminDashboardShell(key: ValueKey('admin'));
    }
  }
}

enum _FlowState { splash, onboarding, login, home, admin }
