/// Video kaydi akisinin anlik durumu (aç/kapa toggle mantigi).
enum RecordingStatus {
  /// Kayit yok.
  idle,

  /// `record/start` istegi gonderildi, onay bekleniyor.
  starting,

  /// Kayit aktif (backend kaydediyor).
  recording,

  /// `record/stop` + dosya indirme suruyor.
  stopping,
}
