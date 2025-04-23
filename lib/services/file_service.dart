import 'dart:io';
import 'package:dio/dio.dart';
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
      final status = await Permission.storage.request();
      return status.isGranted;
    }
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