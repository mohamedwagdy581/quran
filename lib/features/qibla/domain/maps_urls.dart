/// Google Maps links (documented "Maps URLs", api=1). We have no Places API,
/// so nearby mosques are shown by Google Maps itself, around the phone.
abstract final class MapsUrls {
  static const makkahLat = 21.4225241, makkahLng = 39.8261818;

  /// Categorical search; Maps runs it around the user's current location.
  /// (The api=1 search action has no center/coordinates parameter.)
  static String nearbyMosques({String query = 'مسجد'}) =>
      Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': query}).toString();

  /// Directions from the current location to al-Masjid al-Haram.
  static String directionsToHaram() =>
      Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': '$makkahLat,$makkahLng'}).toString();
}
