// providers/paginated_scripts_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:voice_notes_ai/providers/auth_provider.dart';
import 'package:voice_notes_ai/utils/config.dart';

final paginatedScriptsProvider = StateNotifierProvider<PaginatedScriptsNotifier, PaginatedScriptsState>(
      (ref) => PaginatedScriptsNotifier(ref),
);

class PaginatedScriptsState {
  final List<Map<String, dynamic>> scripts;
  final bool isLoading;
  final bool hasMore;
  final int page;

  PaginatedScriptsState({
    required this.scripts,
    required this.isLoading,
    required this.hasMore,
    required this.page,
  });

  PaginatedScriptsState copyWith({
    List<Map<String, dynamic>>? scripts,
    bool? isLoading,
    bool? hasMore,
    int? page,
  }) {
    return PaginatedScriptsState(
      scripts: scripts ?? this.scripts,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
    );
  }
}

class PaginatedScriptsNotifier extends StateNotifier<PaginatedScriptsState> {
  final Ref ref;
  static const int pageSize = 10;

  PaginatedScriptsNotifier(this.ref)
      : super(PaginatedScriptsState(scripts: [], isLoading: false, hasMore: true, page: 1)) {
    fetchScripts();
  }

  Future<void> fetchScripts() async {
    if (state.isLoading || !state.hasMore) return;

    state = state.copyWith(isLoading: true);

    final token = ref.watch(authTokenProvider);
    if(token == null){
      state = state.copyWith(isLoading: false);
      return;
    }
    final url = epReelsGetScriptsUrl
        .replaceFirst("{limit}", pageSize.toString())
        .replaceFirst("{page}", state.page.toString());

    final res = await http.get(Uri.parse(url), headers: {'Authorization': 'Bearer $token'});

    if (res.statusCode == 200) {
      final data = List<Map<String, dynamic>>.from(jsonDecode(res.body));
      final isEnd = data.length < pageSize;

      state = state.copyWith(
        scripts: [...state.scripts, ...data],
        isLoading: false,
        hasMore: !isEnd,
        page: state.page + 1,
      );
    } else {
      state = state.copyWith(isLoading: false);
    }
  }
}
