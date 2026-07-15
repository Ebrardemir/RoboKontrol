/// Backend tabanli fotograf cekme akisinin anlik durumu.
enum CaptureStatus {
  /// Bos / hazir.
  idle,

  /// Snapshot istegi gonderildi, sonuc bekleniyor (POST + indirme).
  requesting,

  /// Foto cekildi, indirildi ve arsive eklendi.
  success,

  /// Bir hata olustu.
  error,
}
