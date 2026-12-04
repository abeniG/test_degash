import '../../../core/database/local_database.dart';
import '../domain/event.dart';

class LocalEventRepository {
  Future<List<Event>> getEvents() async {
    final db = await LocalDatabase.instance.database;
    final rows = await db.query('events', orderBy: 'starts_at ASC');
    return rows.map(Event.fromMap).toList();
  }

  Future<List<String>> getCategories() async {
    final db = await LocalDatabase.instance.database;
    final rows = await db.rawQuery('SELECT DISTINCT category FROM events ORDER BY category');
    return rows.map((row) => row['category']! as String).toList();
  }
}
