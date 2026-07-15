import 'package:flutter/foundation.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/model/media_item.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/model/media_type.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/repository/capture_repository.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/service/media_capture_service.dart';

enum MediaGalleryFilter { all, photos, videos }

/// Backend'deki medya listesini (`GET /media`) yukler ve filtreler.
class MediaGalleryViewModel extends ChangeNotifier {
  MediaGalleryViewModel(this._captureRepository);

  final CaptureRepository _captureRepository;

  bool _isLoading = false;
  String? _errorMessageKey;
  MediaGalleryFilter _selectedFilter = MediaGalleryFilter.all;
  List<MediaItem> _items = const [];

  bool get isLoading => _isLoading;
  String? get errorMessageKey => _errorMessageKey;
  MediaGalleryFilter get selectedFilter => _selectedFilter;
  List<MediaItem> get items => _items;

  List<MediaItem> get filteredItems {
    switch (_selectedFilter) {
      case MediaGalleryFilter.all:
        return _items;
      case MediaGalleryFilter.photos:
        return _items.where((item) => item.type == MediaType.photo).toList();
      case MediaGalleryFilter.videos:
        return _items.where((item) => item.type == MediaType.video).toList();
    }
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessageKey = null;
    notifyListeners();

    try {
      _items = await _captureRepository.getMediaItems();
    } on CaptureException catch (error) {
      _errorMessageKey = error.messageKey;
    } catch (_) {
      _errorMessageKey = 'capture_network_error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectFilter(MediaGalleryFilter filter) {
    _selectedFilter = filter;
    notifyListeners();
  }
}
