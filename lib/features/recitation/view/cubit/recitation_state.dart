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
    this.surahRepeat = 1,
    this.pass = 1,
    this.autoNext = false,
    this.repeatEach = false,
    this.onward = false,
    this.error = false,
  });

  /// [surahRepeat] value that loops the surah until stopped.
  static const endless = 0;
  static const maxSurahRepeat = 99;

  final Reciter reciter;

  /// Surah loaded in the player; null when nothing is queued.
  final int? surah;
  final String surahName;

  /// Ayah being recited (null during the basmala).
  final AyahRef? current;
  final bool playing;
  final bool buffering;

  /// Loop the current ayah.
  final bool repeatOne;

  /// Times the chosen surah is played ([endless] = no limit).
  final int surahRepeat;

  /// Which play-through of the surah this is, from 1.
  final int pass;

  /// Continue to the next surah once this one (and its repeats) ends.
  final bool autoNext;

  /// Surahs reached by [autoNext] are repeated as well, not only the chosen one.
  final bool repeatEach;

  /// The current surah was reached by [autoNext], not chosen by the user.
  final bool onward;

  /// Last action failed (usually no internet for an undownloaded surah).
  final bool error;

  bool get active => surah != null;

  /// Times the current surah is played.
  int get repeats => onward && !repeatEach ? 1 : surahRepeat;

  RecitationState copyWith({
    Reciter? reciter,
    int? Function()? surah,
    String? surahName,
    AyahRef? Function()? current,
    bool? playing,
    bool? buffering,
    bool? repeatOne,
    int? surahRepeat,
    int? pass,
    bool? autoNext,
    bool? repeatEach,
    bool? onward,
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
      surahRepeat: surahRepeat ?? this.surahRepeat,
      pass: pass ?? this.pass,
      autoNext: autoNext ?? this.autoNext,
      repeatEach: repeatEach ?? this.repeatEach,
      onward: onward ?? this.onward,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [
        reciter, surah, surahName, current, playing, buffering, //
        repeatOne, surahRepeat, pass, autoNext, repeatEach, onward, error,
      ];
}
