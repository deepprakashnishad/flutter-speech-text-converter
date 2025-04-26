import 'dart:io';
import 'package:dio/dio.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class FileService {
  static Future<String> getDownloadDirectory() async {
    if (Platform.isAndroid) {
      return (await getExternalStorageDirectory())?.path ??
          (await getApplicationDocumentsDirectory()).path;
    } else {
      return (await getApplicationDocumentsDirectory()).path;
    }
  }

  static Future<bool> requestPermissions() async {
    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      final sdkInt = androidInfo.version.sdkInt;

      if (sdkInt >= 33) {
        // For Android 13 and above, request media-specific permissions
        final photos = await Permission.photos.request();
        final videos = await Permission.videos.request();
        final audio = await Permission.audio.request();

        return photos.isGranted || videos.isGranted || audio.isGranted;
      } else {
        // For Android 12 and below, use general storage permission
        final storage = await Permission.storage.request();
        return storage.isGranted;
      }
    }

    // iOS or other platforms
    return true;
  }

  static Future<File> saveFile({
    required String url,
    required String fileName,
    required void Function(int, int) onProgress,
  }) async {
    final dir = await getDownloadDirectory();
    final filePath = '$dir/$fileName';
    final file = File(filePath);

    final response = await Dio().get(
      url,
      options: Options(responseType: ResponseType.bytes),
      onReceiveProgress: onProgress,
    );

    await file.writeAsBytes(response.data);
    return file;
  }
}