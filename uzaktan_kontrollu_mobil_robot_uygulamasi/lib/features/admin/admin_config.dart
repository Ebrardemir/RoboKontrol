/// Admin paneli ozellik bayraklari.
class AdminConfig {
  AdminConfig._();

  /// Silme / devre-disi birakma / guncelleme islemleri.
  ///
  /// Bu uclar (`DELETE /users/{id}`, `PATCH /robots/{id}` vb.) backend'de HENUZ
  /// yok. Buton ve aksiyonlar kodlandi ama backend hazir olana kadar UI'da
  /// pasif/gizli durur. Arkadasin uclari ekleyince burayi `true` yap — butonlar
  /// otomatik aktiflesir.
  static const bool mutationsEnabled = false;
}
