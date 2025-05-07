// screens/script_list_screen.dart
import 'package:filmmate/screens/script_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:getwidget/getwidget.dart';
import '../models/script.dart';
import '../providers/script_provider.dart';
import '../widgets/banner_ad_widget.dart';

class ScriptListScreen extends ConsumerStatefulWidget {
  const ScriptListScreen({super.key});

  @override
  ConsumerState<ScriptListScreen> createState() => _ScriptListScreenState();
}

class _ScriptListScreenState extends ConsumerState<ScriptListScreen> {
  final ScrollController _scrollController = ScrollController();
  final adInterval = 5;
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.offset >= _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange) {
      ref.read(scriptListProvider.notifier).loadMoreScripts();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scriptListAsync = ref.watch(scriptListProvider);


    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Scripts',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(scriptListProvider.notifier).refreshScripts(),
          ),
        ],
      ),
      body: scriptListAsync.when(
        loading: () => const Center(child: GFLoader(type: GFLoaderType.circle)),
        error: (error, stack) => Center(
          child: GFButton(
            onPressed: () => ref.read(scriptListProvider.notifier).loadInitialScripts(),
            text: 'Retry',
            shape: GFButtonShape.pills,
          ),
        ),
        data: (scripts) {
          if (scripts.isEmpty) {
            return Center(
              child: Text(
                'No scripts found',
                style: GoogleFonts.poppins(fontSize: 16),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.read(scriptListProvider.notifier).refreshScripts(),
            child: ListView.builder(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: scripts.length + ((scripts.length + adInterval) ~/ adInterval),
              itemBuilder: (context, index) {
                const adInterval = 5;

                // Show ad at index 0 and then every (adInterval + 1)th index
                if (index % (adInterval + 1) == 0) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: SizedBox(
                      height: 50,
                      child: BannerAdWidget(),
                    ),
                  );
                }

                // Adjust script index by removing number of ads inserted before this index
                final scriptIndex = index - ((index + adInterval) ~/ (adInterval + 1));

                // Guard against overflow due to async changes
                if (scriptIndex >= scripts.length) {
                  return const SizedBox.shrink();
                }

                final script = scripts[scriptIndex];
                return _ScriptListItem(
                  script: script,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ScriptDetailsScreen(scriptData: script),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _ScriptListItem extends StatelessWidget {
  final Script script;
  final VoidCallback onTap;

  const _ScriptListItem({
    required this.script,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (script.title != null) ...[
                Text(
                  script.title!,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Text(
                script.idea,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              if (script.tone != null) ...[
                Chip(
                  label: Text(
                    script.tone!,
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                  backgroundColor: Colors.blue[50],
                ),
                const SizedBox(height: 8),
              ],
              /*Text(
                script.scene.first,
                style: GoogleFonts.poppins(fontSize: 14),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),*/
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 4,
                      children: (script.hashtags ?? []).take(3).map((tag) {
                        return Chip(
                          label: Text(
                            '#$tag',
                            style: GoogleFonts.poppins(fontSize: 12),
                          ),
                          backgroundColor: Colors.grey[200],
                          visualDensity: VisualDensity.compact,
                        );
                      }).toList(),
                    ),
                  ),
                  Text(
                    _formatDate(script.createdAt),
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}