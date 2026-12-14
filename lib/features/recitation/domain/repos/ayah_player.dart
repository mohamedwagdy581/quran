/// One track of a recitation queue. [ayah] is null for the opening basmala.
typedef AyahTrack = ({Uri uri, int surah, int? ayah, String title, String album});

/// What the player is doing right now.
typedef PlayerSnapshot = ({int? index, bool playing, bool buffering, bool completed});

/// Plays a queue of ayah files. Wraps the audio engine so the cubit can be
/// tested with a fake.
abstract interface class AyahPlayer {
  Stream<PlayerSnapshot> get snapshots;
  Future<void> setQueue(List<AyahTrack> tracks, {int startIndex = 0});
  Future<void> play();
  Future<void> pause();
  Future<void> seekToIndex(int index);
  Future<void> setRepeatOne(bool on);
  Future<void> stop();
  Future<void> dispose();
}
