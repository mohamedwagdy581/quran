import 'package:equatable/equatable.dart';

import '../../../../core/utils/load_status.dart';
import '../../domain/models/zikr.dart';

/// Today's summary of one category, for the home cards.
class TodayProgress extends Equatable {
  const TodayProgress({
    required this.id,
    required this.title,
    required this.done,
    required this.total,
    required this.doneToday,
  });

  final String id;
  final String title;
  final int done;
  final int total;
  final bool doneToday;

  double get ratio => doneToday ? 1 : (total == 0 ? 0 : done / total);

  @override
  List<Object?> get props => [id, title, done, total, doneToday];
}

class AzkarHomeState extends Equatable {
  const AzkarHomeState({
    this.status = LoadStatus.initial,
    this.today = const [],
    this.zikrOfDay,
    this.categoriesCount = 0,
    this.error,
  });

  final LoadStatus status;

  /// Morning and evening progress.
  final List<TodayProgress> today;
  final Zikr? zikrOfDay;
  final int categoriesCount;
  final String? error;

  AzkarHomeState copyWith({
    LoadStatus? status,
    List<TodayProgress>? today,
    Zikr? zikrOfDay,
    int? categoriesCount,
    String? error,
  }) {
    return AzkarHomeState(
      status: status ?? this.status,
      today: today ?? this.today,
      zikrOfDay: zikrOfDay ?? this.zikrOfDay,
      categoriesCount: categoriesCount ?? this.categoriesCount,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, today, zikrOfDay, categoriesCount, error];
}
