import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../theme/app_colors.dart';

/// Lecteur audio intégré : télécharge le fichier puis lit en local (plus fiable sur iOS).
class AudioPlayerWidget extends StatefulWidget {
  const AudioPlayerWidget({super.key, required this.url});

  final String url;

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  final AudioPlayer _player = AudioPlayer();
  bool _playing = false;
  bool _loading = false;
  String? _error;
  String? _lastFilePath;

  @override
  void initState() {
    super.initState();
    _player.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() => _playing = state == PlayerState.playing);
        if (state == PlayerState.stopped || state == PlayerState.completed) {
          _deleteTempFile();
        }
      }
    });
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playing = false);
      _deleteTempFile();
    });
  }

  void _deleteTempFile() {
    final path = _lastFilePath;
    if (path != null) {
      _lastFilePath = null;
      Future.microtask(() {
        try {
          final f = File(path);
          if (f.existsSync()) f.deleteSync();
        } catch (_) {}
      });
    }
  }

  @override
  void dispose() {
    _player.stop();
    _deleteTempFile();
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (_playing) {
      await _player.pause();
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = await http.get(
        Uri.parse(widget.url),
        headers: {
          'Accept': 'audio/*,*/*',
          'User-Agent': 'MakenaMobile/1.0',
        },
      );
      if (response.statusCode != 200) {
        throw Exception('Erreur ${response.statusCode}');
      }
      if (response.bodyBytes.isEmpty) {
        throw Exception('Fichier vide');
      }

      final dir = await getTemporaryDirectory();
      final ext = _guessExtension(response.headers['content-type']);
      final path = '${dir.path}/audio_${DateTime.now().millisecondsSinceEpoch}$ext';
      final file = File(path);
      await file.writeAsBytes(response.bodyBytes);

      _lastFilePath = path;
      // Utiliser l'URI file:// pour une meilleure compatibilité iOS
      final fileUri = file.uri.toString();
      await _player.play(UrlSource(fileUri));

      if (mounted) setState(() => _loading = false);
    } catch (e) {
      _deleteTempFile();
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Impossible de charger l\'audio';
        });
      }
    }
  }

  String _guessExtension(String? contentType) {
    if (contentType == null) return '.mp3';
    if (contentType.contains('mpeg') || contentType.contains('mp3')) return '.mp3';
    if (contentType.contains('wav')) return '.wav';
    if (contentType.contains('webm')) return '.webm';
    if (contentType.contains('ogg')) return '.ogg';
    return '.mp3';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton.filled(
          onPressed: _loading ? null : _togglePlay,
          icon: _loading
              ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Icon(_playing ? Icons.pause : Icons.play_arrow),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.makenaOrange,
            foregroundColor: Colors.white,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _playing ? 'En cours de lecture' : 'Écouter',
                style: TextStyle(
                  color: _error != null ? Colors.red : Colors.grey.shade700,
                ),
              ),
              if (_error != null)
                Text(_error!, style: const TextStyle(fontSize: 12, color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }
}
