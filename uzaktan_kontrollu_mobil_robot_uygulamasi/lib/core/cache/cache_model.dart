/// Cache'e yazilacak modellerin benzersiz kimlik ve donusum yapisini tanimlar.
mixin CacheModel {
  String get id;
  Map<String, dynamic> toJson();
}
