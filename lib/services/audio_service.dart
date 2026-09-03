import 'package:audioplayers/audioplayers.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _player = AudioPlayer();

  Future<void> playCompletionSound() async {
    try {
      // Make sure the file exists at assets/audio/complete.mp3
      await _player.play(AssetSource('audio/complete.mp3'));
    } catch (e) {
      print("Error playing audio: $e");
    }
  }
}
