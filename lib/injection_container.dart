import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/auth_usecases.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/tasks/data/datasources/task_remote_data_source.dart';
import 'features/tasks/data/repositories/task_repository_impl.dart';
import 'features/tasks/domain/repositories/task_repository.dart';
import 'features/tasks/domain/usecases/task_usecases.dart';
import 'features/tasks/presentation/bloc/tasks_bloc.dart';

/// Service locator.
final sl = GetIt.instance;

Future<void> initDependencies() async {
  // External
  sl
    ..registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance)
    ..registerLazySingleton<FirebaseFirestore>(
      () => FirebaseFirestore.instance,
    );

  // ---------- Auth ----------
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => FirebaseAuthDataSource(sl()),
    )
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()))
    ..registerLazySingleton(() => WatchAuthState(sl()))
    ..registerLazySingleton(() => SignIn(sl()))
    ..registerLazySingleton(() => SignUp(sl()))
    ..registerLazySingleton(() => SendPasswordReset(sl()))
    ..registerLazySingleton(() => SignOut(sl()))
    ..registerFactory(
      () => AuthBloc(
        watchAuthState: sl(),
        signIn: sl(),
        signUp: sl(),
        sendPasswordReset: sl(),
        signOut: sl(),
      ),
    );

  // ---------- Tasks ----------
  sl
    ..registerLazySingleton<TaskRemoteDataSource>(
      () => FirestoreTaskDataSource(sl()),
    )
    ..registerLazySingleton<TaskRepository>(() => TaskRepositoryImpl(sl()))
    ..registerLazySingleton(() => WatchTasks(sl()))
    ..registerLazySingleton(() => AddTask(sl()))
    ..registerLazySingleton(() => UpdateTask(sl()))
    ..registerLazySingleton(() => DeleteTask(sl()))
    ..registerLazySingleton(() => ToggleTaskCompletion(sl()))
    ..registerFactoryParam<TasksBloc, String, void>(
      (userId, _) => TasksBloc(
        userId: userId,
        watchTasks: sl(),
        addTask: sl(),
        updateTask: sl(),
        deleteTask: sl(),
        toggleTaskCompletion: sl(),
      ),
    );
}
