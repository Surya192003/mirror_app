import 'package:url_launcher/url_launcher.dart';

class RestaurantCard {
  static Future<void> launchMap(String query) async {
    final Uri mapUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}');
    if (await canLaunchUrl(mapUri)) {
      await launchUrl(mapUri);
    }
  }
}