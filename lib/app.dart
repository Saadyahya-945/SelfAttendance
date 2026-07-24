import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/providers/auth_provider.dart';
import 'data/providers/settings_provider.dart';
import 'data/providers/subject_provider.dart';
import 'presentation/screens/splash/splash_screen.dart';
import 'presentation/screens/auth/user_setup_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/subject_detail/subject_detail_screen.dart';
import 'data/models/subject_model.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()..load()),
        ChangeNotifierProvider(create: (_) => SubjectProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
      ],
      child: Consumer2<AuthProvider, SettingsProvider>(
        builder: (context, auth, settings, _) {
          // Initialize SubjectProvider when user is authenticated
          if (auth.isAuthenticated) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context
                  .read<SubjectProvider>()
                  .initialize(auth.userId);
              context
                  .read<AttendanceProvider>()
                  .initialize(auth.userId);
            });
          }

          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
            initialRoute: AppConstants.splashRoute,
            routes: {
              AppConstants.splashRoute: (_) => const SplashScreen(),
              AppConstants.userSetupRoute: (_) => const UserSetupScreen(),
              AppConstants.homeRoute: (_) => const HomeScreen(),
            },
            onGenerateRoute: (settings_) {
              if (settings_.name == AppConstants.subjectDetailRoute) {
                final subject = settings_.arguments as SubjectModel;
                return MaterialPageRoute(
                  builder: (_) =>
                      SubjectDetailScreen(subject: subject),
                );
              }
              return null;
            },
          );
        },
      ),
    );
  }
}
