import 'package:equatable/equatable.dart';

/// A dhikr the user can count: one of the built-ins or one they added.
class SebhaPhrase extends Equatable {
  const SebhaPhrase({required this.id, required this.text, this.isCustom = false});

  factory SebhaPhrase.custom(String id, String text) =>
      SebhaPhrase(id: id, text: text, isCustom: true);

  final String id;
  final String text;
  final bool isCustom;

  /// The eight phrases that ship with the app. Ids are stable (stored).
  static const builtIns = [
    SebhaPhrase(id: 'b0', text: 'سبحان الله'),
    SebhaPhrase(id: 'b1', text: 'الحمد لله'),
    SebhaPhrase(id: 'b2', text: 'الله أكبر'),
    SebhaPhrase(id: 'b3', text: 'لا إله إلا الله'),
    SebhaPhrase(id: 'b4', text: 'أستغفر الله'),
    SebhaPhrase(id: 'b5', text: 'سبحان الله وبحمده'),
    SebhaPhrase(id: 'b6', text: 'لا حول ولا قوة إلا بالله'),
    SebhaPhrase(id: 'b7', text: 'اللهم صل على محمد'),
  ];

  Map<String, Object> toJson() => {'id': id, 'text': text};

  /// Returns null for malformed entries so one bad record can't break loading.
  static SebhaPhrase? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final text = json['text'];
    if (id is! String || text is! String || id.isEmpty || text.trim().isEmpty) return null;
    return SebhaPhrase.custom(id, text);
  }

  @override
  List<Object?> get props => [id, text, isCustom];
}
