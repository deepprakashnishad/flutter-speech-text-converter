import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/file_service.dart';
import '../services/storage_service.dart';
import '../services/video_service.dart';
import '../utils/config.dart';

final storageServiceProvider = Provider((ref) => StorageService());

class DownloadedVideosNotifier extends StateNotifier<List<Map<String, dynamic>>> {
  final StorageService _storageService;

  DownloadedVideosNotifier(this._storageService) : super([]) {
    _loadVideos();
  }

  Future<void> _loadVideos() async {
    print('Loading videos from storage...');
    try {
      final videos = await _storageService.getDownloadedVideos();
      print('Loaded ${videos.length} videos');
      state = videos;
    } catch (e) {
      print('Error loading videos: $e');
      state = [];
    }
  }

  Future<void> addVideo(Map<String, dynamic> video) async {
    final newState = [...state, video];
    state = newState;
    await _storageService.saveDownloadedVideos(newState);
  }

  Future<void> removeVideo(String path) async {
    final newState = state.where((v) => v['path'] != path).toList();
    state = newState;
    await _storageService.saveDownloadedVideos(newState);
  }

  Future<void> refresh() async {
    await _loadVideos();
  }
}

final downloadedVideosProvider = StateNotifierProvider<DownloadedVideosNotifier, List<Map<String, dynamic>>>(
      (ref) => DownloadedVideosNotifier(ref.read(storageServiceProvider)),
);

final apiServiceProvider = Provider((ref) => VideoService());

final selectedUrlProvider = StateProvider<String>((ref) => '');

final videoInfoProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>((ref, url) async {
  final apiService = ref.read(apiServiceProvider);
  return apiService.getVideoInfo(url);
});

final downloadProvider =
StateNotifierProvider.autoDispose<DownloadNotifier, DownloadState>(
        (ref) => DownloadNotifier(ref.read(apiServiceProvider)));

class DownloadNotifier extends StateNotifier<DownloadState> {
  final VideoService _apiService;
  DownloadNotifier(this._apiService) : super(DownloadInitial());

  Future<void> downloadVideo(String url, String formatId) async {
    state = DownloadInProgress(0);
    try {
      // 1. Request download URL from API
      final result = await _apiService.downloadVideo(url, formatId);

      // 2. Request permissions
      final hasPermission = await FileService.requestPermissions();
      if (!hasPermission) {
        throw Exception('Storage permission denied');
      }

      // 3. Save file to device
      final downloadUrl = '${vidDownLoaderBaseUrl}/files/${result['filename']}';
      final file = await FileService.saveFile(
        url: downloadUrl,
        fileName: result['filename'],
        onProgress: (received, total) {
          if (total != -1) {
            state = DownloadInProgress(received / total);
          }
        },
      );

      state = DownloadSuccess({
        ...result,
        'local_path': file.path,
      });
    } catch (e) {
      state = DownloadFailure(e.toString());
    }
  }
}

// Update DownloadInProgress to include progress value
class DownloadInProgress extends DownloadState {
  final double progress;
  DownloadInProgress(this.progress);
}

abstract class DownloadState {}

class DownloadInitial extends DownloadState {}

// class DownloadInProgress extends DownloadState {}

class DownloadSuccess extends DownloadState {
  final Map<String, dynamic> result;
  DownloadSuccess(this.result);
}

class DownloadFailure extends DownloadState {
  final String error;
  DownloadFailure(this.error);
}