import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/errors/exceptions.dart';
import '../../data/datasources/task_local_datasource.dart';
import '../../data/datasources/supabase_remote_datasource.dart';
import 'task_event.dart';
import 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final SupabaseRemoteDataSource remoteDataSource;
  final TaskLocalDataSource localDataSource;

  TaskBloc({
    required this.remoteDataSource,
    required this.localDataSource,
  }) : super(const TaskInitial()) {
    on<FetchTasksEvent>(_onFetchTasks);
    on<CreateTaskEvent>(_onCreateTask);
    on<UpdateTaskEvent>(_onUpdateTask);
    on<DeleteTaskEvent>(_onDeleteTask);
    on<RefreshTasksEvent>(_onRefreshTasks);
  }

  Future<void> _onFetchTasks(
    FetchTasksEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(const TaskLoading());
    try {
      final tasks = await remoteDataSource.fetchTasks();
      await localDataSource.saveTasks(tasks);
      emit(TaskLoaded(tasks));
    } on ServerException catch (e) {
      // Try to load from local cache
      try {
        final localTasks = await localDataSource.getAllTasks();
        if (localTasks.isNotEmpty) {
          emit(TaskLoaded(localTasks));
        } else {
          emit(TaskError(e.message));
        }
      } catch (_) {
        emit(TaskError(e.message));
      }
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onCreateTask(
    CreateTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      // Save to local first for offline support
      await localDataSource.saveTask(event.task);
      
      // Try to sync with remote
      try {
        final remoteTask = await remoteDataSource.createTask(event.task);
        await localDataSource.saveTask(remoteTask.copyWith(isSynced: true));
        emit(TaskCreated(remoteTask));
      } catch (e) {
        // Keep local version if remote fails
        emit(TaskCreated(event.task));
      }
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onUpdateTask(
    UpdateTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      // Save to local first
      await localDataSource.saveTask(event.task);
      
      // Try to sync with remote
      try {
        final remoteTask = await remoteDataSource.updateTask(event.task);
        await localDataSource.saveTask(remoteTask.copyWith(isSynced: true));
        emit(TaskUpdated(remoteTask));
      } catch (e) {
        emit(TaskUpdated(event.task));
      }
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onDeleteTask(
    DeleteTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      // Delete from local first
      await localDataSource.deleteTask(event.taskId);
      
      // Try to sync with remote
      try {
        await remoteDataSource.deleteTask(event.taskId);
      } catch (e) {
        // Log error but don't fail
      }
      
      emit(TaskDeleted(event.taskId));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onRefreshTasks(
    RefreshTasksEvent event,
    Emitter<TaskState> emit,
  ) async {
    add(const FetchTasksEvent());
  }
}
