import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:filmmate/utils/ad_throttle_manager.dart';
import 'package:filmmate/utils/config.dart';
import 'package:getwidget/getwidget.dart';
import 'package:open_filex/open_filex.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';

import '../providers/video_provider.dart';
import '../widgets/interstitial_ad_manager.dart';
import '../widgets/rewarded_ad_manager.dart';
import 'downloaded_video_screen.dart';

class VideoDownloader extends ConsumerStatefulWidget {
  const VideoDownloader({super.key});

  @override
  ConsumerState<VideoDownloader> createState() => _VideoDownloaderState();
}

class _VideoDownloaderState extends ConsumerState<VideoDownloader> {
  final TextEditingController _urlController = TextEditingController();
  String? _selectedFormatId;

  String _selectedFilter = 'Video & Audio';
  final List<String> _filterOptions = ['Video & Audio', 'Only Video', 'Only Audio', 'All'];

  bool _hasHandledSuccess = false;

  @override
  void initState(){
    super.initState();
    InterstitialAdManager.loadAd(adUnitId: interstitialAdId); // Test
    RewardedAdManager.loadAd(adUnitId: rewardedAdId);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  bool _isValidUrl(String url) {
    final trimmedUrl = url.trim();
    return trimmedUrl.isNotEmpty &&
        (trimmedUrl.startsWith('http://') ||
            trimmedUrl.startsWith('https://'));
  }

  @override
  Widget build(BuildContext context) {
    final downloadState = ref.watch(downloadProvider);
    final selectedUrl = ref.watch(selectedUrlProvider);
    final videoInfoAsync = selectedUrl.isNotEmpty && _isValidUrl(selectedUrl)
        ? ref.watch(videoInfoProvider(_urlController.text.trim()))
        : const AsyncValue.data({});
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
        actions: [
          IconButton(
            icon: const Icon(Icons.video_library),
            onPressed: () {
              AdThrottleManager.showInterstitialWithThrottle(
                onProceed: (){
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const DownloadedVideosScreen()),
                  );
                }
              );
            },
          ),
        ],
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
                    isLoading?
                    const CircularProgressIndicator():
                    GFButton(
                      onPressed: () {
                        String value = _urlController.text.trim();
                        if (!_isValidUrl(value)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Please enter a valid video URL',
                                style: GoogleFonts.poppins(),
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }
                        ref.read(selectedUrlProvider.notifier).state = value;
                      },
                      text: 'Get Info',
                      color: Colors.purple,
                      fullWidthButton: true,
                      size: GFSize.LARGE,
                      shape: GFButtonShape.pills,
                      textStyle: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    )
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

                      if(downloadState is DownloadSuccess){
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if(!_hasHandledSuccess){
                            _handleDownloadSuccess(context, ref, downloadState, info);
                            _hasHandledSuccess = true;
                          }

                        });
                      }

                      List<dynamic> _allFormats = info['formats'];
                      List<dynamic> _filteredFormats = _getFilteredFormats(
                          _selectedFilter,
                          _allFormats
                      );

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
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: DropdownButtonFormField<String>(
                                value: _selectedFilter,
                                decoration: InputDecoration(
                                  labelText: 'Filter Formats',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                ),
                                items: _filterOptions.map((filter) {
                                  return DropdownMenuItem<String>(
                                    value: filter,
                                    child: Text(filter),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedFilter = value!;
                                    _filteredFormats = _getFilteredFormats(_selectedFilter, _allFormats);
                                    print(_filteredFormats);
                                  });
                                },
                              ),
                            ),
                            const SizedBox(height: 16,),
                            Text(
                              'Available Formats:',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ..._filteredFormats.map<Widget>((format) {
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
                                            if (format['has_audio'] == false && format['has_video'] == true)
                                              Text(
                                                'Only Video',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                  color: Colors.orange,
                                                ),
                                              ),
                                            if (format['has_video'] == false && format['has_audio'] == true)
                                              Text(
                                                'Only Audio',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                  color: Colors.blue,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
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
                                  GFButton(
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
                                    text: 'Open File',
                                    color: Colors.deepPurple,
                                    fullWidthButton: true,
                                    size: GFSize.LARGE,
                                    shape: GFButtonShape.pills,
                                    textStyle: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.deepPurple
                                    ),
                                    type: GFButtonType.outline,
                                  )
                                ],
                              ),
                            const SizedBox(height: 20),
                            downloadState is DownloadInProgress?
                            Center(child: CircularProgressIndicator()):
                            GFButton(
                              onPressed:  _selectedFormatId == null
                                  ? null
                                  : () async {
                                if(_selectedFormatId==null){
                                  return;
                                }
                                final isHd = _selectedFormatId!.toLowerCase().contains('480')
                                    || _selectedFormatId!.toLowerCase().contains('720')
                                    || _selectedFormatId!.toLowerCase().contains('1080');
                                if(isHd){
                                  // Show rewarded ad before downloading HD
                                  RewardedAdManager.showAd(
                                    onRewardEarned: () {
                                      _hasHandledSuccess = false;
                                      ref.read(downloadProvider.notifier).downloadVideo(
                                        _urlController.text.trim(),
                                        _selectedFormatId!,
                                      );
                                    },
                                    onAdDismissed: () {
                                      // Optionally show a toast if reward was not earned
                                      if (!_hasHandledSuccess) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('You need to watch the ad to download HD video')),
                                        );
                                      }
                                    },
                                  );
                                }else{
                                  // Free download for lower quality
                                  _hasHandledSuccess = false;
                                  ref.read(downloadProvider.notifier).downloadVideo(
                                    _urlController.text.trim(),
                                    _selectedFormatId!,
                                  );
                                }
                              },
                              color: Colors.purple,
                              text: 'Download Video',
                              fullWidthButton: true,
                              size: GFSize.LARGE,
                              shape: GFButtonShape.pills,
                              textStyle: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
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

  void _handleDownloadSuccess(
      BuildContext context,
      WidgetRef ref,
      DownloadSuccess downloadState,
      Map<String, dynamic> info,
      ) async {
    // Prepare video metadata
    final videoData = {
      'id': '${DateTime.now().millisecondsSinceEpoch}',
      'title': info['title'] ?? 'Untitled',
      'filename': '${info['title'] ?? 'video'}.${downloadState.result['extension'] ?? 'mp4'}',
      'path': downloadState.result['local_path'],
      'thumbnail': info['thumbnail'] ?? '',
      'date': DateTime.now().toIso8601String(),
      'size': downloadState.result['filesize'] ?? 0,
      'duration': info['duration'] ?? 0,
      'resolution': downloadState.result['resolution'] ?? 'Unknown',
      'format': downloadState.result['format'] ?? 'Unknown',
    };

    // Add to storage
    try {
      await ref.read(downloadedVideosProvider.notifier).addVideo(videoData);
      // Show success UI
      _showDownloadSuccess(context, videoData);
    } catch (e) {
      _showDownloadError(context, 'Failed to save video: ${e.toString()}');
    }
  }

  void _showDownloadSuccess(BuildContext context, Map<String, dynamic> video) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Download Complete',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
            Text(
              video['filename'],
              style: GoogleFonts.poppins(fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        backgroundColor: Colors.green,
        action: SnackBarAction(
          label: 'OPEN',
          textColor: Colors.white,
          onPressed: () => _openVideoFile(context, video['path']),
        ),
      ),
    );
  }

  Future<void> _openVideoFile(BuildContext context, String path) async {
    try {
      await OpenFilex.open(path);
    } catch (e) {
      _showDownloadError(context, 'Could not open file: $path');
    }
  }

  void _showDownloadError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: Colors.red,
      ),
    );
  }

  List<dynamic> _getFilteredFormats(_selectedFilter, _allFormats){
    return _allFormats.where((format) {
      final hasAudio = format['has_audio'] == true;
      final hasVideo = format['has_video'] == true;

      switch (_selectedFilter) {
        case 'Video & Audio':
          return hasAudio && hasVideo;
        case 'Only Video':
          return !hasAudio && hasVideo;
        case 'Only Audio':
          return hasAudio && !hasVideo;
        case 'All':
        default:
          return true;
      }
    }).toList();
  }
}