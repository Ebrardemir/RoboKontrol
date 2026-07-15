import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/cache/cache_model.dart';

/// Tum cache yoneticilerinin uymasi gereken temel okuma ve yazma sozlesmesini tanimlar.
abstract class CacheManager<T extends CacheModel> {
  CacheManager({required this.path});

  final String path;

  Future<void> init();
  Future<void> clearCache();

  Future<void> saveItem(T item);
  Future<T?> getItem(String id);
  Future<void> deleteItem(String id);
  Future<List<T>> getAllItems();
}
