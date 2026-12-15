import 'package:equatable/equatable.dart';

import 'zikr.dart';

/// A readable list of azkar: a bundled category (morning, sleep...) or a
/// Hisn al-Muslim chapter (id `hisn_<n>`).
class AzkarCategory extends Equatable {
  const AzkarCategory({
    required this.id,
    required this.title,
    required this.items,
    this.source,
  });

  final String id;
  final String title;
  final List<Zikr> items;

  /// Name of the book the text was taken from, shown under the content.
  final String? source;

  int get total => items.length;

  @override
  List<Object?> get props => [id, title, items, source];
}
