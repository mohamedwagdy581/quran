import 'package:equatable/equatable.dart';

class Sadaka extends Equatable {
  const Sadaka({required this.verse, required this.names});

  final String verse;
  final List<String> names;

  @override
  List<Object?> get props => [verse, names];
}
