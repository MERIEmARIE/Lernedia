
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/locale/locale_cubit.dart';
import '../l10n/generated/app_localizations.dart';

import '../screens/authentication/welcome_screen.dart';
import '../screens/authentication/login.dart';
import '../screens/authentication/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/onboarding/learning_profile_screen.dart';
import '../screens/onboarding/topics_screen.dart';

import '../core/theme/app_theme.dart';

class LernediaApp extends StatelessWidget {
  const LernediaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LocaleCubit(),
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) {
          return MaterialApp(
            title: 'Lernedia',
            debugShowCheckedModeBanner: false,

            theme: AppTheme.lightTheme,

            locale: locale,

            supportedLocales: const [
              Locale('en'),
              Locale('fr'),
              Locale('ar'),
            ],

            localizationsDelegates:
                AppLocalizations.localizationsDelegates,

            home: const WelcomeScreen(),

            routes: {
              LoginScreen.routeName: (context) => LoginScreen(),
              RegisterScreen.routeName: (context) => RegisterScreen(),
              HomeScreen.routeName: (context) => HomeScreen(),
              LearningProfileScreen.routeName:
                  (context) => LearningProfileScreen(),
              TopicsScreen.routeName: (context) => TopicsScreen(),
            },
          );
        },
      ),
    );
  }
}
