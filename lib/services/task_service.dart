import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<TaskModel>> getColocationTasks(String colocationId) {
    return _firestore
        .collection('colocations')
        .doc(colocationId)
        .collection('tasks')
        .orderBy('dueDate', descending: false)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => TaskModel.fromFirestore(d)).toList());
  }

  Future<void> addTask(String colocationId, TaskModel task) async {
    await _firestore
        .collection('colocations')
        .doc(colocationId)
        .collection('tasks')
        .add(task.toMap());
  }
}
