/// Groups of tajweed rules that share one colour. The order is the class
/// number in `assets/data/tajweed.json` (see `tool/tajweed/build_tajweed.py`).
enum TajweedRule { ghunnah, qalqalah, madd2, madd246, madd45, madd6, silent }

/// One coloured stretch of `Ayah.text`, from [start] up to (not including) [end].
typedef TajweedRun = ({int start, int end, TajweedRule rule});
