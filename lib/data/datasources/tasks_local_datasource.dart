import 'package:hive/hive.dart';
import '../models/task_model.dart';


class TasksLocalDataSource {
final Box<TaskModel> box;
final Box syncBox;
TasksLocalDataSource(this.box, this.syncBox);


List<TaskModel> getAll() => box.values.toList()..sort((a,b)=>a.order.compareTo(b.order));


Future<void> save(TaskModel task) async {
await box.put(task.id, task);
}


Future<void> delete(String id) async {
await box.delete(id);
}


Future<void> addToQueue(Map<String, dynamic> op) async {
final id = DateTime.now().millisecondsSinceEpoch.toString();
await syncBox.put(id, op);
}


Future<Map<String, dynamic>?> getNextOp() async {
if (syncBox.isEmpty) return null;
final key = syncBox.keys.first;
return {'key': key, 'op': syncBox.get(key)};
}


Future<void> removeOp(dynamic key) async {
await syncBox.delete(key);
}
}