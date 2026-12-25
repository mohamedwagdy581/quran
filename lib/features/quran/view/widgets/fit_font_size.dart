/// Largest font size between [min] and [max], to a quarter of a pixel, whose
/// content is no taller than [maxHeight]. Returns [min] when none fits.
double fitFontSize({
  required double maxHeight,
  required double min,
  required double max,
  required double Function(double size) heightAt,
}) {
  const step = .25;
  if (heightAt(max) <= maxHeight) return max;
  var fits = 0;
  var tooBig = ((max - min) / step).ceil();
  while (tooBig - fits > 1) {
    final mid = (fits + tooBig) ~/ 2;
    if (heightAt(min + mid * step) <= maxHeight) {
      fits = mid;
    } else {
      tooBig = mid;
    }
  }
  return min + fits * step;
}
