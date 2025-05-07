import 'package:share_plus/share_plus.dart';
import 'dart:io';

void shareVideo(String filePath) {
  final file = File(filePath);
  if (file.existsSync()) {
    Share.shareXFiles(
      [XFile(filePath)],
      text: 'Check out this video!',
    );
  } else {
    print('File not found: $filePath');
  }
}
