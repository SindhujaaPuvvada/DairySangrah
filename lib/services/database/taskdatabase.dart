import 'package:farm_expense_mangement_app/services/supabaseService.dart';
import '../../models/tasks.dart';

class DbServicesForTask {
  DbServicesForTask();

  Future<void> infoToServerSingleTask(Task task) async {
    return await SupabaseService.client.from('Tasks').insert(task.toDB());
  }

  Future<List<Map<String, dynamic>>> infoFromServer(String taskId) async {
    return await SupabaseService.client
        .from('Tasks')
        .select()
        .eq('taskId', taskId)
        .order('taskShowDate', ascending: true);
  }

  Future<List<Map<String, dynamic>>> infoFromServerAllTasks(
    String farmId,
  ) async {
    DateTime now = DateTime.now();
    final startOfDay = DateTime(
      now.year,
      now.month,
      now.day,
    ).toIso8601String().split('.')[0];
    final endOfDay = DateTime(
      now.year,
      now.month,
      now.day,
      23,
      59,
      59,
      999,
    ).toIso8601String().split('.')[0];

    return await SupabaseService.client
        .from('Tasks')
        .select()
        .eq('farmId', farmId)
        .not('taskShowDate', 'is', null)
        .or(
          'taskClosedDate.is.null, and(taskClosedDate.gte.$startOfDay,taskClosedDate.lte.$endOfDay)',
        )
        .order('taskClosedDate', nullsFirst: true);
  }

  Future<void> closeTaskByTitle(
    String farmId,
    String freq,
    String title,
  ) async {
    await SupabaseService.client
        .from('Tasks')
        .update({
          'taskClosedDate': DateTime.now().toIso8601String().split('.')[0],
        })
        .eq('farmId', farmId)
        .eq('taskFrequency', freq)
        .eq('taskTitle', title);
    return;
  }

  Future<void> closeTask(List<String> taskIds) async {
    String now = DateTime.now().toIso8601String().split('.')[0];
    return await SupabaseService.client
        .from('Tasks')
        .update({'taskClosedDate': now})
        .inFilter('taskId', taskIds);
  }

  Future<void> defaultTasksForNewFarm(String farmId) async {
    return await SupabaseService.client.rpc(
      'create_new_farm_tasks',
      params: {'farm_id': farmId},
    );
  }
}
