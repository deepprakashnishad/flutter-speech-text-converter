import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voice_notes_ai/providers/auth_provider.dart';
import '../models/script.dart';
import '../screens/script_detail_screen.dart';
import '../services/script_api.dart'; // <-- Replace with your Sails.js call
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';

final selectedToneProvider = StateProvider<String>((ref) => "Funny");
final selectedLanguageProvider = StateProvider<String>((ref) => "hindi");
final selectedVideoLengthProvider = StateProvider<String>((ref) => "30 secs");

final scriptsPerPageProvider = Provider<int>((ref) => 10); // Configurable pagination

final scriptListProvider = StateNotifierProvider<ScriptListNotifier, AsyncValue<List<Script>>>((ref) {
  final perPage = ref.watch(scriptsPerPageProvider);
  return ScriptListNotifier(ref, perPage: perPage);
});

final scriptProvider = StateNotifierProvider<ScriptNotifier, AsyncValue<Map<String, dynamic>>>(
        (ref) => ScriptNotifier(ref)
);

class ScriptListNotifier extends StateNotifier<AsyncValue<List<Script>>> {
  final int perPage;
  final ref;
  bool isLoadingMore = false;
  bool hasMore = true;

  ScriptListNotifier(this.ref, {required this.perPage}) : super(const AsyncValue.loading()) {
    loadInitialScripts();
  }

  Future<void> loadInitialScripts() async {
    try {
      state = const AsyncValue.loading();
      final scripts = await ScriptApi.getScripts(
        limit: perPage,
        offset: 0,
        token: ref.read(authTokenProvider)
      );
      state = AsyncValue.data(scripts);
      hasMore = scripts.length >= perPage;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> loadMoreScripts() async {
    if (isLoadingMore || !hasMore) return;
    try {
      isLoadingMore = true;
      final currentScripts = state.value ?? [];
      final newScripts = await ScriptApi.getScripts(
        limit: perPage,
        offset: currentScripts.length,
        token: ref.read(authTokenProvider)
      );

      hasMore = newScripts.length >= perPage;
      state = AsyncValue.data([...currentScripts, ...newScripts]);
    } catch (e) {
      // You might want to handle this error differently
      debugPrint('Error loading more scripts: $e');
    } finally {
      isLoadingMore = false;
    }
  }

  Future<void> refreshScripts() async {
    hasMore = true;
    await loadInitialScripts();
  }
}

class ScriptNotifier extends StateNotifier<AsyncValue<Map<String, dynamic>>> {
  final Ref ref;
  ScriptNotifier(this.ref) : super(const AsyncValue.data({}));

  Future<void> generateScript(String idea, String tone, String language,
      String videoLength, BuildContext context) async {
    final token = ref.read(authTokenProvider);
    if(token == null){
      return;
    }
    state = const AsyncLoading();
    try {
      ref.read(isLoadingProvider.notifier).state = true;
      final result = await ScriptApi.generate(
          idea: idea, tone: tone, language: language,
          videoLength: videoLength, token: token);
      state = AsyncValue.data(result);
      ref.read(isLoadingProvider.notifier).state = false;
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, __, ___) => ScriptDetailsScreen(scriptData:  Script.fromJson(result['script'])),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );

    } catch (e) {
      ref.read(isLoadingProvider.notifier).state = false;
      state = AsyncValue.error(e, StackTrace.current);
      final snackBar = SnackBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        content: AwesomeSnackbarContent(
          title: 'Failed',
          message: 'Something went wrong. Try again later.',
          contentType: ContentType.failure,
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    }
  }
}
