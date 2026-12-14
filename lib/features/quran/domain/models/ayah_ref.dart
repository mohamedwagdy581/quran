import 'package:equatable/equatable.dart';

/// Points at one ayah (surah number + ayah number inside it).
class AyahRef extends Equatable {
  const AyahRef(this.surah, this.ayah);

  final int surah;
  final int ayah;

  Map<String, Object> toJson() => {'s': surah, 'a': ayah};

  static AyahRef? fromJson(Object? json) {
    if (json is! Map) return null;
    final s = json['s'], a = json['a'];
    return s is int && a is int ? AyahRef(s, a) : null;
  }

  @override
  List<Object?> get props => [surah, ayah];
}
