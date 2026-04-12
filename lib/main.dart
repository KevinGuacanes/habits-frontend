import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'config/theme.dart';
import 'core/services/token_service.dart';

import 'data/datasources/habit_remote_datasource.dart';
import 'data/datasources/auth_remote_datasource.dart';
import 'data/datasources/admin_remote_datasource.dart';
import 'data/datasources/profile_remote_datasource.dart';
import 'data/repositories/habit_repository_impl.dart';
import 'data/repositories/auth_repository_impl.dart';

import 'domain/usecases/get_habits.dart';
import 'domain/usecases/create_habit.dart';
import 'domain/usecases/update_habit.dart';
import 'domain/usecases/delete_habit.dart';
import 'domain/usecases/check_habit.dart';
import 'domain/usecases/get_habit_stats.dart';
import 'domain/usecases/login.dart';
import 'domain/usecases/register.dart';

import 'presentation/providers/habit_provider.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/admin_provider.dart';
import 'presentation/providers/profile_provider.dart';
import 'presentation/providers/theme_provider.dart';
import 'presentation/providers/admin_settings_provider.dart';

import 'presentation/screens/main_navigation.dart';
import 'presentation/screens/create_habit_screen.dart';
import 'presentation/screens/habit_detail_screen.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/register_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await TokenService.init();
  runApp(const HabitsApp());
}

class HabitsApp extends StatelessWidget {
  const HabitsApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ─── Inyección de dependencias ───
    final habitDataSource = HabitRemoteDataSource();
    final habitRepo = HabitRepositoryImpl(remoteDataSource: habitDataSource);

    final authDataSource = AuthRemoteDataSource();
    final authRepo = AuthRepositoryImpl(remoteDataSource: authDataSource);

    final adminDataSource = AdminRemoteDataSource();
    final profileDataSource = ProfileRemoteDataSource();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            loginUseCase: Login(authRepo),
            registerUseCase: Register(authRepo),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => HabitProvider(
            habitRepository: habitRepo,
            getHabitsUseCase: GetHabits(habitRepo),
            createHabitUseCase: CreateHabit(habitRepo),
            updateHabitUseCase: UpdateHabit(habitRepo),
            deleteHabitUseCase: DeleteHabit(habitRepo),
            checkHabitUseCase: CheckHabit(habitRepo),
            getHabitStatsUseCase: GetHabitStats(habitRepo),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AdminProvider(dataSource: adminDataSource),
        ),
        ChangeNotifierProvider(
          create: (_) => ProfileProvider(dataSource: profileDataSource),
        ),
        ChangeNotifierProvider(create: (_) => AdminSettingsProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (_, theme, _) => MaterialApp(
          title: 'Habits Tracker',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: theme.mode,
          initialRoute: TokenService.hasToken ? '/' : '/login',
          routes: {
            '/': (_) => const MainNavigation(),
            '/login': (_) => const LoginScreen(),
            '/register': (_) => const RegisterScreen(),
            '/create': (_) => const CreateHabitScreen(),
            '/detail': (_) => const HabitDetailScreen(),
          },
        ),
      ),
    );
  }
}
