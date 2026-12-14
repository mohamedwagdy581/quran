import 'package:equatable/equatable.dart';

import '../../../../core/utils/load_status.dart';
import '../../domain/models/ayah.dart';
import '../../domain/models/ayah_ref.dart';
import '../../domain/models/surah.dart';

class ReaderState extends Equatable {
  const ReaderState({
    this.status = LoadStatus.initial,
    this.surahs = const [],
    this.surah,
    this.ayahs = const [],
    this.basmala = '',
    this.focus,
    this.anchor,
    this.page = 1,
    this.bookmarks = const {},
  });

  final LoadStatus status;

  /// All surahs (names for headers in mushaf mode).
  final List<Surah> surahs;

  /// Surah shown in the app bar (in mushaf mode: the one at the top of the page).
  final Surah? surah;

  /// Ayahs of [surah] (verses mode).
  final List<Ayah> ayahs;
  final String basmala;

  /// Ayah to scroll to and highlight (opened from last read, search, bookmarks).
  final AyahRef? focus;

  /// Reading position shared by both modes: where verses mode opens and what
  /// gets saved as last read.
  final AyahRef? anchor;

  /// Current Mushaf page.
  final int page;
  final Set<AyahRef> bookmarks;

  ReaderState copyWith({
    LoadStatus? status,
    List<Surah>? surahs,
    Surah? surah,
    List<Ayah>? ayahs,
    String? basmala,
    AyahRef? focus,
    AyahRef? anchor,
    int? page,
    Set<AyahRef>? bookmarks,
  }) {
    return ReaderState(
      status: status ?? this.status,
      surahs: surahs ?? this.surahs,
      surah: surah ?? this.surah,
      ayahs: ayahs ?? this.ayahs,
      basmala: basmala ?? this.basmala,
      focus: focus ?? this.focus,
      anchor: anchor ?? this.anchor,
      page: page ?? this.page,
      bookmarks: bookmarks ?? this.bookmarks,
    );
  }

  @override
  List<Object?> get props => [status, surahs, surah, ayahs, basmala, focus, anchor, page, bookmarks];
}
