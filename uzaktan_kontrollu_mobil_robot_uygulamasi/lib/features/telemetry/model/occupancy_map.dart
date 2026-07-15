/// `/ws` `type:"map"` mesajindan gelen occupancy grid haritasi.
///
/// `data` satir-oncelikli (row-major) occupancy degerleridir:
/// 0 = bos, 100 = dolu, -1 = bilinmeyen.
class OccupancyMap {
  const OccupancyMap({
    required this.width,
    required this.height,
    required this.resolution,
    required this.originX,
    required this.originY,
    required this.data,
  });

  final int width;
  final int height;

  /// Hucre boyutu (metre).
  final double resolution;

  /// (0,0) hucresinin dunya koordinatindaki konumu.
  final double originX;
  final double originY;

  final List<int> data;

  bool get isValid => width > 0 && height > 0 && data.length == width * height;

  /// (col,row) hucresinin occupancy degeri; sinir disinda -1.
  int cellAt(int col, int row) {
    if (col < 0 || row < 0 || col >= width || row >= height) return -1;
    return data[row * width + col];
  }

  factory OccupancyMap.fromJson(Map<String, dynamic> json) {
    // Backend duz `origin_x`/`origin_y` gonderir; eski format ise ic ice
    // `origin: {x, y}` idi. Ikisini de destekle.
    final origin = json['origin'];
    double resolveOrigin(String flatKey, String nestedKey) {
      final flat = (json[flatKey] as num?)?.toDouble();
      if (flat != null) return flat;
      if (origin is Map) return (origin[nestedKey] as num?)?.toDouble() ?? 0;
      return 0;
    }

    return OccupancyMap(
      width: (json['width'] as num?)?.toInt() ?? 0,
      height: (json['height'] as num?)?.toInt() ?? 0,
      resolution: (json['resolution'] as num?)?.toDouble() ?? 0.05,
      originX: resolveOrigin('origin_x', 'x'),
      originY: resolveOrigin('origin_y', 'y'),
      data: (json['data'] as List?)
              ?.map((e) => (e as num?)?.toInt() ?? -1)
              .toList(growable: false) ??
          const [],
    );
  }
}
