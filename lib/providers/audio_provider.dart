import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AudioProvider with ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  PlayerState _playerState = PlayerState.stopped;
  String? _currentAudioUrl;

  PlayerState get playerState => _playerState;
  String? get currentAudioUrl => _currentAudioUrl;

  AudioProvider() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      _playerState = state;
      notifyListeners();
    });
  }

  Future<void> playAudio(String url) async {
    if (_playerState == PlayerState.playing && _currentAudioUrl == url) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.stop();
      _currentAudioUrl = url;
      await _audioPlayer.play(UrlSource(url));
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
