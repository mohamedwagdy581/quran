import 'package:equatable/equatable.dart';

class AllahName extends Equatable {
  const AllahName({required this.name, required this.meaning});

  final String name;
  final String meaning;

  @override
  List<Object?> get props => [name, meaning];
}

class AsmaaAllah extends Equatable {
  const AsmaaAllah({required this.intro, required this.names});

  final String intro;
  final List<AllahName> names;

  @override
  List<Object?> get props => [intro, names];
}
