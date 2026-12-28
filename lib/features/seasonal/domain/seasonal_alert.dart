import 'package:equatable/equatable.dart';

/// One reminder planned for a fixed moment (fasting days, Ramadan).
class SeasonalAlert extends Equatable {
  const SeasonalAlert({required this.at, required this.title, required this.body, required this.route});

  final DateTime at;

  /// [route] is the screen opened when the reminder is tapped.
  final String title, body, route;

  @override
  List<Object?> get props => [at, title, body, route];
}
