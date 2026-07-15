/// Uygulamanin backend baglanti adreslerini **tek yerden** yonetir.
///
/// Iki ayri hedef vardir:
///   1) Auth sunucusu (ngrok uzerinden) — giris, robot listesi, robot-token.
///      [authBaseUrl] ile yonetilir.
///   2) Secilen robotun backend'i (ayni agdaki IP:port) — WS, kamera, medya.
///      [baseUrl] / [wsUrl] / [cameraStreamUrl] ile yonetilir ve robot
///      secildiginde [setRobotEndpoint] ile guncellenir.
///
/// Robot backend'i JWT bekledigi icin, robot secildiginde alinan robot-token
/// [setRobotToken] ile saklanir; WS ve kamera adreslerine `?token=...` olarak,
/// medya isteklerine ise `Authorization: Bearer ...` olarak eklenir.
class AppConfig {
  AppConfig._();

  // ============================================================
  // AUTH SUNUCUSU (ngrok) — DEGISTIRILECEK YER
  // ============================================================
  static const String defaultAuthBaseUrl =
      'https://gallows-amenity-cognition.ngrok-free.dev';

  // ============================================================
  // ROBOT BACKEND varsayilani — robot secilince ustune yazilir.
  // (Ag testi/manuel deneme icin baslangic degeri.)
  // ============================================================
  static const String defaultBaseUrl = 'http://10.114.155.57';

  /// WebSocket icin ayri URL. null/bos ise baseUrl'den turetilir
  /// (http→ws, https→wss). Yol yoksa '/ws' otomatik eklenir.
  static String? defaultWsUrl;
  static const String cameraStreamPath = '/stream';

  static String _authBaseUrl = _stripSlash(defaultAuthBaseUrl);
  static String _baseUrl = _stripSlash(defaultBaseUrl);
  static String? _wsUrl = _resolveWs(defaultWsUrl);

  /// Secilen robota baglanmak icin auth sunucusundan alinan kisa omurlu token.
  /// Robot backend'i her istekte bunu dogrular.
  static String? _robotToken;

  // ---- Auth sunucusu ----

  /// Auth sunucusu (ngrok) tabani. Giris / robot listesi / robot-token burada.
  static String get authBaseUrl => _authBaseUrl;

  static void setAuthBaseUrl(String value) {
    final v = _stripSlash(value);
    if (v.isEmpty) return;
    _authBaseUrl = v.contains('://') ? v : 'https://$v';
  }

  // ---- Robot backend (turetilmis adresler) ----

  /// REST API + snapshot/media tabani (secili robotun adresi).
  static String get baseUrl => _baseUrl;

  /// WebSocket adresi (yol '/ws' garanti). Token varsa `?token=` eklenir.
  static String get wsUrl => _appendToken(_wsUrl ?? _deriveWs(_baseUrl));

  /// Kamera MJPEG akis tabani (`/stream/{type}` servis tarafinda eklenir).
  /// Token bu tabana DEGIL, tur eklendikten sonra servis icinde eklenir.
  static String get cameraStreamUrl => '$_baseUrl$cameraStreamPath';

  /// Aktif robot-token (yoksa null).
  static String? get robotToken => _robotToken;

  static bool get hasRobotToken =>
      _robotToken != null && _robotToken!.isNotEmpty;

  /// Loopback (kendine isaret eden) adresler — bunlar /robots'tan gelirse
  /// gercek robota ulasilamaz, bu yuzden defaultBaseUrl'deki IP'ye cevrilir.
  static const Set<String> _loopbackHosts = {
    '127.0.0.1',
    'localhost',
    '0.0.0.0',
    '::1',
  };

  /// Robot secildiginde adresini ayarlar: `http://<host>:<port>` ve WS bundan
  /// turetilir.
  ///
  /// auth server `/robots`'ta robot host'unu cogu zaman `127.0.0.1` (loopback)
  /// dondurur (DEFAULT_ROBOT_HOST ayarlanmamissa). Loopback gelirse robota
  /// ulasilamaz; bu durumda [defaultBaseUrl]'deki gercek IP kullanilir. Port
  /// her zaman /robots'tan gelir (robot_2 -> 8082).
  static void setRobotEndpoint(String host, int port) {
    var h = host.trim();
    if (h.isEmpty) return;

    if (_loopbackHosts.contains(h.toLowerCase())) {
      final fallback = Uri.tryParse(defaultBaseUrl)?.host ?? '';
      if (fallback.isNotEmpty &&
          !_loopbackHosts.contains(fallback.toLowerCase())) {
        h = fallback;
      }
    }

    final hasScheme = h.contains('://');
    _baseUrl = _stripSlash(hasScheme ? '$h:$port' : 'http://$h:$port');
    _wsUrl = null; // baseUrl'den turetilsin
  }

  /// Robot-token'i ayarlar (robot secilince auth sunucusundan alinir).
  static void setRobotToken(String? token) {
    _robotToken = (token == null || token.trim().isEmpty) ? null : token.trim();
  }

  /// HTTP tabanini elle gunceller. 'http://192.168.1.50:8081' gibi.
  static void setBaseUrl(String value) {
    final v = _stripSlash(value);
    if (v.isEmpty) return;
    _baseUrl = v.contains('://') ? v : 'http://$v';
  }

  /// WebSocket adresini gunceller; null/bos → baseUrl'den turetmeye gecer.
  static void setWsUrl(String? value) {
    _wsUrl = _resolveWs(value);
  }

  static void reset() {
    _authBaseUrl = _stripSlash(defaultAuthBaseUrl);
    _baseUrl = _stripSlash(defaultBaseUrl);
    _wsUrl = _resolveWs(defaultWsUrl);
    _robotToken = null;
  }

  // ---- Yardimci normalizasyon ----

  static String _stripSlash(String url) =>
      url.trim().replaceAll(RegExp(r'/+$'), '');

  /// URL'e robot-token'i query param olarak ekler (varsa). Mevcut query'yi korur.
  static String _appendToken(String url) {
    final token = _robotToken;
    if (token == null || token.isEmpty) return url;
    final sep = url.contains('?') ? '&' : '?';
    return '$url${sep}token=${Uri.encodeQueryComponent(token)}';
  }

  /// WS URL'sini normalize eder: yol yoksa/sadece '/' ise '/ws' ekler.
  static String? _resolveWs(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final stripped = _stripSlash(raw);
    final uri = Uri.tryParse(stripped);
    if (uri != null && (uri.path.isEmpty || uri.path == '/')) {
      return '$stripped/ws';
    }
    return stripped;
  }

  /// https→wss / http→ws cevirip '/ws' ekler.
  static String _deriveWs(String base) {
    final uri = Uri.parse(base);
    final scheme = uri.scheme == 'https' ? 'wss' : 'ws';
    final portPart = uri.hasPort ? ':${uri.port}' : '';
    return '$scheme://${uri.host}$portPart/ws';
  }
}
