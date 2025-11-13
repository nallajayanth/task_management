import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'core/config/supabase_config.dart';
import 'core/services/supabase_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/task_completion_service.dart';
import 'data/datasources/auth_local_datasource.dart';
import 'data/datasources/auth_remote_datasource.dart';
import 'data/datasources/task_local_datasource.dart';
import 'data/datasources/supabase_remote_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/usecases/auth_usecases.dart';
import 'presentation/blocs/auth_bloc.dart';
import 'presentation/blocs/auth_event.dart';
import 'presentation/blocs/auth_state.dart';
import 'presentation/blocs/task_bloc.dart';
import 'presentation/blocs/task_event.dart';
import 'presentation/pages/login_page.dart';
import 'presentation/pages/tasks_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive for local storage (MUST be first)
  await Hive.initFlutter();
  
  // Initialize notifications
  await NotificationService().init();
  
  // Initialize task completion service
  final completionService = TaskCompletionService();
  await completionService.init();
  
  // Clean up old Hive data if it exists
  try {
    // Delete old boxes to prevent schema conflicts
    if (Hive.isBoxOpen(StorageConstants.tasksBoxName)) {
      await Hive.box(StorageConstants.tasksBoxName).clear();
    }
    if (Hive.isBoxOpen(StorageConstants.commentsBoxName)) {
      await Hive.box(StorageConstants.commentsBoxName).clear();
    }
    if (Hive.isBoxOpen(StorageConstants.syncQueueBoxName)) {
      await Hive.box(StorageConstants.syncQueueBoxName).clear();
    }
  } catch (e) {
    // Ignore errors during cleanup
  }
  
  // Initialize task local data source
  final taskLocalDataSource = TaskLocalDataSource();
  await taskLocalDataSource.init();

  // Initialize Supabase
  if (SupabaseConfig.isConfigured()) {
    await SupabaseService().initialize(
      SupabaseConfig.supabaseUrl,
      SupabaseConfig.supabaseAnonKey,
    );
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        // Provide services and data sources
        RepositoryProvider<FlutterSecureStorage>(
          create: (_) => const FlutterSecureStorage(),
        ),
        RepositoryProvider<Dio>(
          create: (_) => Dio(BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            connectTimeout: ApiConstants.apiTimeout,
            receiveTimeout: ApiConstants.apiTimeout,
          )),
        ),
        RepositoryProvider<SupabaseService>(
          create: (_) => SupabaseService(),
        ),
        RepositoryProvider<TaskLocalDataSource>(
          create: (_) => TaskLocalDataSource(),
        ),
        RepositoryProvider<SupabaseRemoteDataSource>(
          create: (context) => SupabaseRemoteDataSource(
            supabaseService: context.read<SupabaseService>(),
          ),
        ),
        RepositoryProvider<AuthLocalDataSource>(
          create: (context) => AuthLocalDataSource(
            context.read<FlutterSecureStorage>(),
          ),
        ),
        RepositoryProvider<AuthRemoteDataSource>(
          create: (context) => AuthRemoteDataSource(
            dio: context.read<Dio>(),
            secureStorage: context.read<FlutterSecureStorage>(),
          ),
        ),
        RepositoryProvider<AuthRepository>(
          create: (context) => AuthRepositoryImpl(
            remoteDataSource: context.read<AuthRemoteDataSource>(),
            localDataSource: context.read<AuthLocalDataSource>(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              loginUseCase: LoginUseCase(context.read<AuthRepository>()),
              logoutUseCase: LogoutUseCase(context.read<AuthRepository>()),
              isAuthenticatedUseCase: IsAuthenticatedUseCase(context.read<AuthRepository>()),
              localDataSource: context.read<AuthLocalDataSource>(),
            )..add(const AuthCheckRequested()),
          ),
          BlocProvider<TaskBloc>(
            create: (context) => TaskBloc(
              remoteDataSource: context.read<SupabaseRemoteDataSource>(),
              localDataSource: context.read<TaskLocalDataSource>(),
            )..add(const FetchTasksEvent()),
          ),
        ],
        child: MaterialApp(
          title: 'Collaborative Task Manager',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          home: const RootScreen(),
        ),
      ),
    );
  }
}

class RootScreen extends StatelessWidget {
  const RootScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthLoading) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  const Text('Loading...'),
                ],
              ),
            ),
          );
        } else if (state is AuthAuthenticated) {
          return const TasksPage();
        } else {
          return const LoginPage();
        }
      },
    );
  }
}

