import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/diagnosis_provider.dart';
import 'providers/education_provider.dart';
import 'providers/history_provider.dart';
import 'providers/navigation_provider.dart';
import 'providers/questionnaire_provider.dart';
import 'screens/app_root.dart';
import 'services/api_client.dart';
import 'services/auth_api.dart';
import 'services/mental_health_api.dart';
import 'services/token_storage.dart';

import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  runApp(const MentalHealthApp());
}

class MentalHealthApp extends StatelessWidget {
  const MentalHealthApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiClient = ApiClient();
    final authApi = AuthApi(apiClient);
    final mentalHealthApi = MentalHealthApi(apiClient);
    final tokenStorage = TokenStorage();

    return MultiProvider(
      providers: [
        Provider.value(value: apiClient),
        Provider.value(value: authApi),
        Provider.value(value: mentalHealthApi),
        Provider.value(value: tokenStorage),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(apiClient, authApi, tokenStorage),
        ),
        ChangeNotifierProvider(
          create: (_) => QuestionnaireProvider(mentalHealthApi),
        ),
        ChangeNotifierProvider(
          create: (_) => DiagnosisProvider(mentalHealthApi),
        ),
        ChangeNotifierProvider(
          create: (_) => HistoryProvider(mentalHealthApi),
        ),
        ChangeNotifierProvider(
          create: (_) => EducationProvider(mentalHealthApi),
        ),
        ChangeNotifierProvider(
          create: (_) => NavigationProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Mental Health',
        theme: AppTheme.build(),
        debugShowCheckedModeBanner: false,
        home: const AppRoot(),
      ),
    );
  }
}
