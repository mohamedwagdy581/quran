import 'package:equatable/equatable.dart';

import '../../../../core/utils/load_status.dart';
import '../../domain/models/azkar_category.dart';

class ChapterListState extends Equatable {
  const ChapterListState({
    this.status = LoadStatus.initial,
    this.chapters = const [],
    this.visible = const [],
    this.query = '',
    this.error,
  });

  final LoadStatus status;
  final List<AzkarCategory> chapters;

  /// [chapters] filtered by [query].
  final List<AzkarCategory> visible;
  final String query;
  final String? error;

  ChapterListState copyWith({
    LoadStatus? status,
    List<AzkarCategory>? chapters,
    List<AzkarCategory>? visible,
    String? query,
    String? error,
  }) {
    return ChapterListState(
      status: status ?? this.status,
      chapters: chapters ?? this.chapters,
      visible: visible ?? this.visible,
      query: query ?? this.query,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, chapters, visible, query, error];
}
