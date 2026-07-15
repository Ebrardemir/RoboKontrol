import 'package:hive_flutter/hive_flutter.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/cache/cache_manager.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/cache/cache_model.dart';

typedef FromJson<T> = T Function(Map<String, dynamic> json);

/// Hive uzerinden generic olarak veri saklayan somut cache yoneticisidir.
class HiveCacheManager<T extends CacheModel> extends CacheManager<T> {
  HiveCacheManager({required super.path, required this.fromJson});

  final FromJson<T> fromJson;
  late Box<Map> _box;

  @override
  Future<void> init() async {
    _box = await Hive.openBox<Map>(path);
  }

  @override
  Future<void> clearCache() async {
    await _box.clear();
  }

  @override
  Future<void> saveItem(T item) async {
    await _box.put(item.id, item.toJson());
  }

  @override
  Future<T?> getItem(String id) async {
    final raw = _box.get(id);
    if (raw == null) return null;
    return fromJson(Map<String, dynamic>.from(raw));
  }

  @override
  Future<void> deleteItem(String id) async {
    await _box.delete(id);
  }

  @override
  Future<List<T>> getAllItems() async {
    return _box.values
        .map((e) => fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
