import 'package:equatable/equatable.dart';

import '../../../../core/utils/load_status.dart';
import '../../domain/models/azkar_category.dart';

class ZikrReaderState extends Equatable {
  const ZikrReaderState({
    this.status = LoadStatus.initial,
    this.category,
    this.left = const [],
    this.doneToday = false,
    this.error,
  });

  final LoadStatus status;
  final AzkarCategory? category;

  /// Remaining count per zikr, same order as `category.items`.
  final List<int> left;
  final bool doneToday;
  final String? error;

  int get done => left.where((n) => n == 0).length;
  int get total => left.length;
  bool get isComplete => total > 0 && done == total;

  ZikrReaderState copyWith({
    LoadStatus? status,
    AzkarCategory? category,
    List<int>? left,
    bool? doneToday,
    String? error,
  }) {
    return ZikrReaderState(
      status: status ?? this.status,
      category: category ?? this.category,
      left: left ?? this.left,
      doneToday: doneToday ?? this.doneToday,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, category, left, doneToday, error];
}
