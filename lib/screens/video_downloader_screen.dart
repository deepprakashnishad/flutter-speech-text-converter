import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:open_filex/open_filex.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';

import '../providers/video_provider.dart';

class VideoDownloader extends ConsumerStatefulWidget {
  const VideoDownloader({super.key});

  @override
  ConsumerState<VideoDownloader> createState() => _VideoDownloaderState();
}

class _VideoDownloaderState extends ConsumerState<VideoDownloader> {
  final TextEditingController _urlController = TextEditingController();
  String? _selectedFormatId;
  Map<String, String> _downloadedFormats = {};

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  bool _isValidUrl(String url) {
    return url.startsWith('http://') || url.startsWith('https://');
  }

  @override
  Widget build(BuildContext context) {
    final downloadState = ref.watch(downloadProvider);
    final videoInfoAsync = ref.watch(videoInfoProvider(_urlController.text.trim()));
    final isLoading = videoInfoAsync.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Video Downloader',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _urlController,
                      decoration: InputDecoration(
                        labelText: 'Enter Video URL',
                        hintText: 'https://youtube.com/watch?v=...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.paste),
                          onPressed: () async {
                            final data = await Clipboard.getData('text/plain');
                            if (data != null && data.text != null) {
                              _urlController.text = data.text!;
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    isLoading? const CircularProgressIndicator():ElevatedButton(
                        onPressed: () {
                          String value = _urlController.text.trim();
                          if (_isValidUrl(value) && value.isNotEmpty) {
                            ref.read(selectedUrlProvider.notifier).state = value;
                          }
                        },
                        child: Text("Get Info")
                    ),
                  ],
                ),
              )
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Consumer(
                builder: (context, ref, child) {
                  final selectedUrl = ref.watch(selectedUrlProvider);
                  if(selectedUrl == ""){
                    return Text("Please enter a valid video url");
                  }
                  final videoInfoAsync = ref.watch(videoInfoProvider(selectedUrl));

                  return videoInfoAsync.when(
                    loading: () => _urlController.text.trim().isEmpty
                        ? const Center(
                      child: Text('Enter a valid video URL'),
                    )
                        : const Center(child: CircularProgressIndicator()),
                    error: (error, _) => Center(
                      child: Text(
                        'Error: ${error.toString()}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                    data: (info) {
                      if (info.isEmpty) {
                        return const Center(
                          child: Text('No video information available'),
                        );
                      }

                      return SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  children: [
                                    if (info['thumbnail'] != null)
                                      Center(
                                        child: Image.network(
                                          info['thumbnail'],
                                          height: 180,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    const SizedBox(height: 16),
                                    Text(
                                      info['title'] ?? 'Untitled',
                                      style: GoogleFonts.poppins(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Duration: ${_formatDuration(info['duration'])}',
                                      style: GoogleFonts.poppins(
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Available Formats:',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...info['formats'].map<Widget>((format) {
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: RadioListTile<String>(
                                  title: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${format['resolution']} (${format['format_note']})',
                                              style: GoogleFonts.poppins(
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            Text(
                                              '${_formatFileSize(format['filesize'])} • ${format['ext'].toUpperCase()} • ${format['fps']}fps',
                                              style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ],
                                        )
                                      ),
                                      /*IconButton(
                                        icon: const Icon(Icons.download_for_offline_rounded),
                                        tooltip: 'Download',
                                        onPressed: () async {
                                          ref
                                          .read(downloadProvider.notifier)
                                          .downloadVideo(
                                            _urlController.text.trim(),
                                            _selectedFormatId!,
                                          );
                                        },
                                      )*/
                                    ],
                                  ),
                                  value: format['format_id'],
                                  groupValue: _selectedFormatId,
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedFormatId = value;
                                    });
                                  },
                                ),
                              );
                            }).toList(),
                            const SizedBox(height: 20),
                            if (downloadState is DownloadInProgress)
                              LinearPercentIndicator(
                                padding: EdgeInsets.zero,
                                lineHeight: 8.0,
                                percent: 0.5,
                                backgroundColor: Colors.grey[300],
                                progressColor: Colors.blue,
                                animation: true,
                                animateFromLastPercent: true,
                              ),
                            if (downloadState is DownloadFailure)
                              Text(
                                'Error: ${downloadState.error}',
                                style: const TextStyle(color: Colors.red),
                              ),
                            if (downloadState is DownloadSuccess)
                              Column(
                                children: [
                                  const Icon(Icons.check_circle,
                                      color: Colors.green, size: 48),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Download Complete!',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ],
                              ),
                            if (downloadState is DownloadSuccess)
                              Column(
                                children: [
                                  ElevatedButton(
                                    onPressed: () async {
                                      try{
                                        String path = downloadState.result['local_path'];
                                        final result = await OpenFilex.open(path);
                                        print('Open Result: ${result.message}');
                                      }catch(e){
                                        AwesomeSnackbarContent(
                                          title: 'Oops!',
                                          message: 'Could not open your file',
                                          contentType: ContentType.failure,
                                        );
                                      }

                                    },
                                    child: Text('Open File'),
                                  ),
                                ],
                              ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: _selectedFormatId == null
                                  ? null
                                  : () async {
                                ref.read(downloadProvider.notifier).downloadVideo(
                                  _urlController.text.trim(),
                                  _selectedFormatId!,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 50),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Download Video',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(int? seconds) {
    if (seconds == null) return 'Unknown';
    final duration = Duration(seconds: seconds);
    return "${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}";
  }

  String _formatFileSize(int? bytes) {
    if (bytes == null || bytes <= 0) return 'Unknown size';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}