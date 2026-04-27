import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import './config/app_theme.dart';
import './providers/auth_provider.dart';
import './providers/goal_provider.dart';
import './providers/theme_provider.dart';
import './screens/add_goal_screen.dart';
import './screens/home_screen.dart';
import './screens/login_screen.dart';
import './screens/settings_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final themeProvider = await ThemeProvider.create();
  runApp(GoalListApp(themeProvider: themeProvider));
}

class GoalListApp extends StatelessWidget {
  final ThemeProvider themeProvider;
  const GoalListApp({super.key, required this.themeProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, GoalProvider>(
          create: (_) => GoalProvider(),
          update: (_, auth, goalProvider) {
            goalProvider!.setUser(auth.userId);
            return goalProvider;
          },
        ),
      ],
      child: const _AppRouter(),
    );
  }
}

class _AppRouter extends StatelessWidget {
  const _AppRouter();

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final themeProvider = context.watch<ThemeProvider>();

    final router = GoRouter(
      refreshListenable: authProvider,
      redirect: (context, state) {
        final isAuthenticated = authProvider.isAuthenticated;
        final isOnLogin = state.matchedLocation == '/login';

        if (!isAuthenticated && !isOnLogin) return '/login';
        if (isAuthenticated && isOnLogin) return '/';
        return null;
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/add',
          builder: (context, state) => const AddGoalScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    );

    final fontFamily = themeProvider.effectiveFontFamily;
    final isDark = themeProvider.themeMode == ThemeMode.dark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        gradient: AppThemes.backgroundGradient(
          isDark ? Brightness.dark : Brightness.light,
        ),
      ),
      child: MaterialApp.router(
        title: 'Speed Ball Run',
        debugShowCheckedModeBanner: false,
        theme: AppThemes.light(fontFamily: fontFamily),
        darkTheme: AppThemes.dark(fontFamily: fontFamily),
        themeMode: themeProvider.themeMode,
        routerConfig: router,
        builder: themeProvider.textScaleMode == 'custom'
            ? (context, child) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(themeProvider.textScale),
                  ),
                  child: child!,
                );
              }
            : null,
      ),
    );
  }
}
