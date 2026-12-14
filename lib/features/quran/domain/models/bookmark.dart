import 'package:equatable/equatable.dart';

import 'ayah_ref.dart';

class Bookmark extends Equatable {
  const Bookmark({required this.ref, required this.createdAt});

  final AyahRef ref;
  final DateTime createdAt;

  Map<String, Object> toJson() => {...ref.toJson(), 't': createdAt.millisecondsSinceEpoch};

  static Bookmark? fromJson(Object? json) {
    final ref = AyahRef.fromJson(json);
    if (ref == null || json is! Map) return null;
    final t = json['t'];
    return Bookmark(
      ref: ref,
      createdAt: DateTime.fromMillisecondsSinceEpoch(t is int ? t : 0),
    );
  }

  @override
  List<Object?> get props => [ref];
}
