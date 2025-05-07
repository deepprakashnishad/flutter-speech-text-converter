import 'package:filmmate/utils/config.dart';
import 'package:filmmate/utils/share_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:getwidget/getwidget.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:open_filex/open_filex.dart';

import '../providers/video_provider.dart';

class DownloadedVideosScreen extends ConsumerStatefulWidget {
  const DownloadedVideosScreen({super.key});

  @override
  ConsumerState<DownloadedVideosScreen> createState() => _DownloadedVideosScreenState();
}

class _DownloadedVideosScreenState extends ConsumerState<DownloadedVideosScreen> {
  final List<BannerAd> _ads = [];

  void _loadAds() {
    for (int i = 0; i < 5; i++) {
      final ad = BannerAd(
        adUnitId: bannerAdId, // Replace with your real ad unit
        size: AdSize.banner,
        request: AdRequest(),
        listener: BannerAdListener(),
      )..load();
      _ads.add(ad);
    }
  }

  @override
  void initState(){
    _loadAds();
  }

  @override
  Widget build(BuildContext context) {
    final downloadedVideos = ref.watch(downloadedVideosProvider);
    final adInterval = 5;
    final numberOfAds = (downloadedVideos.length < adInterval)
        ? 1
        : (downloadedVideos.length ~/ adInterval);

    final itemCount = downloadedVideos.length + numberOfAds;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Downloaded Videos',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: downloadedVideos.isEmpty
      ? Center(
        child: Text(
          'No videos downloaded yet',
          style: GoogleFonts.poppins(),
        ),
      )
      : RefreshIndicator(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: itemCount,
          itemBuilder: (context, index) {
            const adInterval = 5;

            // Show ad at every (adInterval + 1)th position starting at 0
            if (index % (adInterval + 1) == 0) {
              final adIndex = index ~/ (adInterval + 1);
              if (adIndex < _ads.length && _ads[adIndex] != null) {
                final ad = _ads[adIndex]!;
                return Container(
                  height: ad.size.height.toDouble(),
                  width: ad.size.width.toDouble(),
                  child: AdWidget(ad: ad),
                );
              } else {
                return const SizedBox.shrink();
              }
            }

            final actualIndex = index - ((index + adInterval) ~/ (adInterval + 1));
            final video = downloadedVideos[actualIndex];

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image on the left
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child:video['thumbnail']?.isNotEmpty ?? false
                          ? Image.network(
                        video['thumbnail']!,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      )
                      : const Icon(Icons.video_library, color: Colors.purple),
                    ),
                    const SizedBox(width: 12),
                    // Content on the right
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title
                          Text(
                            video['title'] ?? 'Unknown video',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w800
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          const SizedBox(height: 4),
                          // Subtitle (limit characters)
                          Text(
                            video['path'] ?? '',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          // Action buttons
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                onPressed: () async {
                                  try {
                                    final result = await OpenFilex.open(video['path']!);
                                    print('Open Result: ${result.message}');
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Could not open the file',
                                          style: GoogleFonts.poppins(),
                                        ),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                                icon: Icon(
                                  Icons.open_in_new,
                                  color: Colors.deepPurpleAccent,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () async {
                                  await ref
                                      .read(downloadedVideosProvider.notifier)
                                      .removeVideo(video['path']!);
                                },
                              ),
                              IconButton(
                                  onPressed: (){
                                    shareVideo(video['path']);
                                  },
                                  icon: Icon(
                                    Icons.share,
                                    color: Colors.teal,
                                  )
                              )
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        onRefresh: () async {
          await ref.read(downloadedVideosProvider.notifier).refresh();
        },
      ),
    );
  }

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return '';
    }
  }

  @override
  void dispose() {
    for (final ad in _ads) {
      ad?.dispose();
    }
    super.dispose();
  }
}