import 'package:equatable/equatable.dart';

import 'ayah_ref.dart';

/// Where the reader stopped last time (saved automatically).
class LastRead extends Equatable {
  const LastRead({required this.ref, required this.page, required this.at});

  final AyahRef ref;
  final int page;
  final DateTime at;

  Map<String, Object> toJson() => {...ref.toJson(), 'p': page, 't': at.millisecondsSinceEpoch};

  static LastRead? fromJson(Object? json) {
    final ref = AyahRef.fromJson(json);
    if (ref == null || json is! Map) return null;
    final p = json['p'], t = json['t'];
    if (p is! int || t is! int) return null;
    return LastRead(ref: ref, page: p, at: DateTime.fromMillisecondsSinceEpoch(t));
  }

  @override
  List<Object?> get props => [ref, page, at];
}
