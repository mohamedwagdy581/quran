import 'package:equatable/equatable.dart';

/// One of the ten companions promised Paradise.
class Mobashar extends Equatable {
  const Mobashar({
    required this.name,
    required this.life,
    required this.burialPlace,
    required this.bio,
    required this.image,
  });

  final String name;
  final String life;
  final String burialPlace;
  final String bio;

  /// Asset path, e.g. `assets/images/Abu_bakr.png`.
  final String image;

  @override
  List<Object?> get props => [name, life, burialPlace, bio, image];
}
