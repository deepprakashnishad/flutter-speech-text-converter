// screens/my_scripts_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getwidget/getwidget.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../providers/paginated_scripts_provider.dart';
import 'login_screen.dart';

class MyScriptsScreen extends ConsumerStatefulWidget {
  const MyScriptsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MyScriptsScreen> createState() => _MyScriptsScreenState();
}

class _MyScriptsScreenState extends ConsumerState<MyScriptsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.position.pixels;

      if (currentScroll >= maxScroll - 200) {
        ref.read(paginatedScriptsProvider.notifier).fetchScripts();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(paginatedScriptsProvider);
    final token = ref.watch(authTokenProvider);
    if (token == true) {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("🎬 My Scripts", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: GFColors.DARK,
      ),
      body: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(12),
        itemCount: state.scripts.length + 1,
        itemBuilder: (_, index) {
          if (index == state.scripts.length) {
            if (state.hasMore) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              );
            } else {
              return const SizedBox.shrink(); // End of list
            }
          }

          final script = state.scripts[index];
          return GFCard(
            title: GFListTile(
              title: Text(
                script['idea'],
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              subTitle: Text("Tone: ${script['tone']}", style: GoogleFonts.poppins()),
            ),
            content: Text(
              script['script'],
              style: GoogleFonts.poppins(fontSize: 14),
            ),
            buttonBar: GFButtonBar(
              children: [
                GFButton(
                  onPressed: () {},
                  text: 'Like',
                  type: GFButtonType.outline2x,
                  size: GFSize.SMALL,
                ),
                GFButton(
                  onPressed: () {},
                  text: 'Share',
                  type: GFButtonType.outline2x,
                  size: GFSize.SMALL,
                ),
                GFButton(
                  onPressed: () {
                    // Copy to clipboard or share
                  },
                  text: "Copy",
                  type: GFButtonType.outline2x,
                  size: GFSize.SMALL,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
