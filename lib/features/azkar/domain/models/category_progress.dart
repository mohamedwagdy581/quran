import 'package:equatable/equatable.dart';

/// Today's state of one category: remaining count per zikr and whether the
/// whole category was completed today.
class CategoryProgress extends Equatable {
  const CategoryProgress({required this.left, required this.doneToday});

  final List<int> left;
  final bool doneToday;

  int get done => left.where((n) => n == 0).length;
  int get total => left.length;

  @override
  List<Object?> get props => [left, doneToday];
}
