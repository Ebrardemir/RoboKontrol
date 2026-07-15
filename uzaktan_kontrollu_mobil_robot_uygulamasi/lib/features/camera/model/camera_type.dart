/// Canli kamera akisinin anlik baglanti durumu.
enum CameraConnectionState {
  /// Baglaniliyor / ilk kare bekleniyor (yeniden baglanma dahil).
  connecting,

  /// Akis canli; kareler geliyor.
  live,

  /// Baglanti kurulamadi / koptu / dondu.
  error,
}

/// Backend'in destekledigi kamera akis turleri.
///
/// Her tur, MJPEG endpoint'inin yol parcasina ([wireName]) karsilik gelir:
/// `GET /stream/{wireName}` (orn. `/stream/rgb`, `/stream/thermal`).
enum CameraType { rgb, depth, night, thermal }

extension CameraTypeX on CameraType {
  /// `/stream/{...}` yolunda kullanilan backend tanimlayicisi.
  String get wireName {
    switch (this) {
      case CameraType.rgb:
        return 'rgb';
      case CameraType.depth:
        return 'depth';
      case CameraType.night:
        return 'night';
      case CameraType.thermal:
        return 'thermal';
    }
  }

  /// UI tarafindaki string mod kimligini ('rgb', 'thermal'...) enum'a cevirir.
  /// Bilinmeyen deger gelirse guvenli varsayilan olarak [CameraType.rgb] doner.
  static CameraType fromId(String id) {
    switch (id) {
      case 'depth':
        return CameraType.depth;
      case 'night':
        return CameraType.night;
      case 'thermal':
        return CameraType.thermal;
      case 'rgb':
      default:
        return CameraType.rgb;
    }
  }
}
