import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/booking_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'services/google_auth_service.dart';
import 'theme/app_theme.dart';
import 'widgets/fastboat_splash_screen.dart';
import 'widgets/state_views.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GoogleAuthService.ensureFirebaseInitialized();
  runApp(const FastBoatApp());
}

class FastBoatApp extends StatefulWidget {
  final bool showSplash;

  const FastBoatApp({
    super.key,
    this.showSplash = true,
  });

  @override
  State<FastBoatApp> createState() => _FastBoatAppState();
}

class _FastBoatAppState extends State<FastBoatApp> {
  late bool _showingSplash;

  @override
  void initState() {
    super.initState();
    _showingSplash = widget.showSplash;
  }

  void _finishSplash() {
    if (!mounted || !_showingSplash) return;
    setState(() {
      _showingSplash = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<BookingProvider>(
          create: (_) => BookingProvider()..init(),
        ),
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider()..loadTheme(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'SegaraGo — Tiket Fast Boat Sanur ke Nusa Penida',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: _showingSplash
                ? FastBoatSplashScreen(onFinished: _finishSplash)
                : Consumer<BookingProvider>(
                    builder: (context, provider, _) {
                      if (provider.isLoading) {
                        return const Scaffold(body: LoadingStateView());
                      }
                      if (provider.errorMessage != null) {
                        return Scaffold(
                          body: ErrorStateView(
                            message: provider.errorMessage!,
                            onRetry: provider.init,
                          ),
                        );
                      }
                      if (!provider.isAuthenticated) {
                        return AuthScreen(provider: provider);
                      }
                      return HomeScreen(provider: provider);
                    },
                  ),
          );
        },
      ),
    );
  }
}
