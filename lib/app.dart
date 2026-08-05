import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/notifications_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/ui_provider.dart';
import 'providers/wallet_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_colors.dart';
import 'theme/app_palette.dart';
import 'theme/app_theme.dart';
import 'widgets/app_dots_loader.dart';

class VeegilApp extends StatelessWidget {
  const VeegilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider()),
        ChangeNotifierProvider(create: (_) => NotificationsProvider()),
        ChangeNotifierProvider(create: (_) => UiProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) {
          final brightness = theme.resolvedBrightness;
          theme.applyResolvedPalette();

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Veegil',
            theme: buildLightTheme(),
            darkTheme: buildDarkTheme(),
            themeMode: theme.themeMode,
            builder: (context, child) {
              // Always bind from ThemeProvider — never from ThemeData construction side effects.
              theme.applyResolvedPalette();
              final palette = theme.resolvedPalette;
              final overlay = brightness == Brightness.dark
                  ? SystemUiOverlayStyle.light.copyWith(
                      statusBarColor: Colors.transparent,
                      systemNavigationBarColor: palette.background,
                      systemNavigationBarIconBrightness: Brightness.light,
                    )
                  : SystemUiOverlayStyle.dark.copyWith(
                      statusBarColor: Colors.transparent,
                      systemNavigationBarColor: palette.background,
                      systemNavigationBarIconBrightness: Brightness.dark,
                    );
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: overlay,
                child: AppThemeBinding(
                  brightness: brightness,
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
            home: const _Bootstrap(),
          );
        },
      ),
    );
  }
}

/// Backwards-compatible alias used by existing `main.dart`.
typedef FinPayApp = VeegilApp;

enum _Phase { splash, onboarding, app }

class _Bootstrap extends StatefulWidget {
  const _Bootstrap();

  @override
  State<_Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<_Bootstrap> {
  _Phase _phase = _Phase.splash;
  bool _walletBound = false;
  String? _loadedForToken;

  @override
  Widget build(BuildContext context) {
    switch (_phase) {
      case _Phase.splash:
        return SplashScreen(
          onFinished: ({required bool onboardingDone}) {
            setState(() {
              _phase = onboardingDone ? _Phase.app : _Phase.onboarding;
            });
          },
        );
      case _Phase.onboarding:
        return OnboardingScreen(
          onComplete: () => setState(() => _phase = _Phase.app),
        );
      case _Phase.app:
        return Consumer2<AuthProvider, WalletProvider>(
          builder: (context, auth, wallet, _) {
            if (!auth.isReady) {
              return Scaffold(
                backgroundColor: context.palette.background,
                body: const AppLoadingBlock(message: 'Preparing your wallet…'),
              );
            }

            if (!_walletBound) {
              wallet.bindClient(auth.client);
              _walletBound = true;
            }

            if (auth.isLoggedIn) {
              final token = auth.token;
              if (token != null && token != _loadedForToken) {
                _loadedForToken = token;
                final cachedBalance = auth.user?.balance;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  if (cachedBalance != null) {
                    wallet.seedBalance(cachedBalance);
                  }
                  wallet.refresh();
                });
              }
              return const MainShell();
            }

            if (_loadedForToken != null) {
              _loadedForToken = null;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                wallet.reset();
              });
            }
            return const LoginScreen();
          },
        );
    }
  }
}
