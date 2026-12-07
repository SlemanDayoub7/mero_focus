import 'package:audioplayers/audioplayers.dart';

class TeacherSpeechService {
  TeacherSpeechService() : _player = AudioPlayer();

  final AudioPlayer _player;

  Future<void> speak(TeacherPhrase phrase) async {
    await _player.stop();
    await _player.play(AssetSource('audio/teacher/${phrase.fileName}'));
  }

  Future<void> dispose() => _player.dispose();
}

enum TeacherPhrase {
  welcome('welcome.mp3'),
  focusStart('focus_start.mp3'),
  focusComplete('focus_complete.mp3'),
  breakStart('break_start.mp3'),
  breakComplete('break_complete.mp3'),
  longBreak('long_break.mp3'),
  encourage('encourage.mp3'),
  paused('paused.mp3'),
  resumed('resumed.mp3'),
  almostDone('almost_done.mp3');

  const TeacherPhrase(this.fileName);
  final String fileName;
}
