import 'package:equatable/equatable.dart';

import '../../../quran/domain/models/ayah_ref.dart';
import '../../domain/models/reciter.dart';

class RecitationState extends Equatable {
  const RecitationState({
    required this.reciter,
    this.surah,
    this.surahName = '',
    this.current,
    this.playing = false,
    this.buffering = false,
    this.repeatOne = false,
    this.error = false,
  });

  final Reciter reciter;

  /// Surah loaded in the player; null when nothing is queued.
  final int? surah;
  final String surahName;

  /// Ayah being recited (null during the basmala).
  final AyahRef? current;
  final bool playing;
  final bool buffering;
  final bool repeatOne;

  /// Last action failed (usually no internet for an undownloaded surah).
  final bool error;

  bool get active => surah != null;

  RecitationState copyWith({
    Reciter? reciter,
    int? Function()? surah,
    String? surahName,
    AyahRef? Function()? current,
    bool? playing,
    bool? buffering,
    bool? repeatOne,
    bool? error,
  }) {
    return RecitationState(
      reciter: reciter ?? this.reciter,
      surah: surah != null ? surah() : this.surah,
      surahName: surahName ?? this.surahName,
      current: current != null ? current() : this.current,
      playing: playing ?? this.playing,
      buffering: buffering ?? this.buffering,
      repeatOne: repeatOne ?? this.repeatOne,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [reciter, surah, surahName, current, playing, buffering, repeatOne, error];
}
