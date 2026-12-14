import 'package:equatable/equatable.dart';

/// One zikr/dua and how many times it is said.
class Zikr extends Equatable {
  const Zikr({required this.text, required this.count});

  final String text;
  final int count;

  @override
  List<Object?> get props => [text, count];
}
