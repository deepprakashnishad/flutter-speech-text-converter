import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:voice_notes_ai/models/script.dart';

class ScriptDetailsScreen extends StatelessWidget {
  final Script scriptData;

  const ScriptDetailsScreen({super.key, required this.scriptData});

  @override
  Widget build(BuildContext context) {
    final title = scriptData.title ?? 'No Title';
    final caption = scriptData.caption ?? '';
    final hashtags = List<String>.from(scriptData.hashtags ?? []);
    final scenes = List<Map<String, dynamic>>.from(scriptData.scene ?? []);

    final scriptText = _generateScriptText(scriptData);

    return Scaffold(
      appBar: AppBar(
        title: Text("🎬 Script Preview", style: GoogleFonts.poppins()),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            tooltip: "Copy Script",
            onPressed: () {
              Clipboard.setData(ClipboardData(text: scriptText));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Copied to clipboard!")),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: "Share Script",
            onPressed: () => Share.share(scriptText),
          ),
          /*IconButton(
            icon: const Icon(Icons.download),
            tooltip: "Export (Coming Soon)",
            onPressed: () {
              // TODO: Implement PDF export or file saving
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Export feature coming soon!")),
              );
            },
          )*/
        ],
      ),
      body: Scrollbar(
        thumbVisibility: true,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(title, style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text(caption, style: GoogleFonts.poppins(fontSize: 16)),
                      const SizedBox(height: 10),
                    ],
                  ),
                )
              ),
              Card(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 8.0),
                  child: Column(
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: hashtags.map((tag) => Chip(label: Text(tag))).toList(),
                      ),
                      const SizedBox(height: 20),
                      Text("🎬 Scenes", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 10),
                      ...scenes.asMap().entries.map((entry) {
                        final index = entry.key;
                        final scene = entry.value;
                        debugPrint("Rendering scene $index: $scene");
                        return ScriptSceneTile(scene: scene, index: index);
                      }).toList()
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  String _generateScriptText(Script data) {
    final buffer = StringBuffer();
    buffer.writeln("🎬 ${data.title}\n");
    buffer.writeln("${data.caption}\n");
    if (data.hashtags!= null) {
      buffer.writeln((data.hashtags as List).join(" "));
    }
    buffer.writeln("\n============================\n");

    final scenes = List<Map<String, dynamic>>.from(data.scene ?? []);
    for (var i = 0; i < scenes.length; i++) {
      final scene = scenes[i];
      buffer.writeln("Scene ${i + 1}");
      buffer.writeln("Visuals: ${scene['visuals']}");
      if (scene['music'] != null && scene['music'].toString().isNotEmpty) {
        buffer.writeln("Music: ${scene['music']}");
      }
      buffer.writeln("Dialog:");
      for (var line in scene['dialog']) {
        buffer.writeln("${line['name']}: ${line['line']}");
      }
      buffer.writeln("\n----------------------------\n");
    }

    return buffer.toString();
  }
}

class ScriptSceneTile extends StatelessWidget {
  final Map<String, dynamic> scene;
  final int index;

  const ScriptSceneTile({super.key, required this.scene, required this.index});

  @override
  Widget build(BuildContext context) {
    final visuals = scene['visuals'] ?? 'No visuals';
    final music = scene['music'] ?? '';
    final dialog = List<Map<String, dynamic>>.from(scene['dialog'] ?? []);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 4,
      child: ExpansionTile(
        title: Text("Scene ${index + 1}", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        childrenPadding: const EdgeInsets.all(12),
        children: [
          Row(
            children: [
              const Icon(Icons.image, size: 18, color: Colors.grey),
              const SizedBox(width: 6),
              Expanded(child: Text("Visuals: $visuals", style: GoogleFonts.poppins(fontSize: 14))),
            ],
          ),
          if (music.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.music_note, size: 18, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(child: Text("Music: $music", style: GoogleFonts.poppins(fontSize: 14))),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Text("Dialogues:", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          ...dialog.map((d) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("${d['name']}: ", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                  Expanded(child: Text(d['line'], style: GoogleFonts.poppins())),
                ],
              ),
            );
          }).toList()
        ],
      ),
    );
  }
}