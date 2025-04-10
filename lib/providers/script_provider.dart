import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voice_notes_ai/providers/auth_provider.dart';
import '../services/script_api.dart'; // <-- Replace with your Sails.js call
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';

final selectedToneProvider = StateProvider<String>((ref) => "Funny");

final scriptProvider = StateNotifierProvider<ScriptNotifier, AsyncValue<Map<String, dynamic>>>(
        (ref) => ScriptNotifier(ref)
);

class ScriptNotifier extends StateNotifier<AsyncValue<Map<String, dynamic>>> {
  final Ref ref;
  ScriptNotifier(this.ref) : super(const AsyncValue.data({}));

  Future<void> generateScript(String idea, String tone, BuildContext context) async {
    final token = ref.read(authTokenProvider);
    if(token == null){
      return;
    }
    state = const AsyncLoading();
    try {

      final result = await ScriptApi.generate(idea: idea, tone: tone, token: token);
      state = AsyncValue.data(result);

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("🎬 Generated Script"),
          content: SingleChildScrollView(
            child: Text(result["script"] ?? "No output", style: const TextStyle(fontSize: 14)),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close"))
          ],
        ),
      );
    } catch (e) {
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
