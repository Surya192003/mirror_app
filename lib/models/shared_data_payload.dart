import 'dart:convert';

class SharedDataPayload {
  final String stateLabel;
  final double hrv;
  final double gsr;
  final double temp;
  final String recentNote;
  final double? latitude;
  final double? longitude;
  final bool shareBiometrics;
  final bool shareNote;
  final bool shareLocation;

  SharedDataPayload({
    required this.stateLabel,
    required this.hrv,
    required this.gsr,
    required this.temp,
    required this.recentNote,
    this.latitude,
    this.longitude,
    this.shareBiometrics = true,
    this.shareNote = true,
    this.shareLocation = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'state': stateLabel,
      'hrv': shareBiometrics ? hrv : null,
      'gsr': shareBiometrics ? gsr : null,
      'temp': shareBiometrics ? temp : null,
      'note': shareNote ? recentNote : null,
      'lat': shareLocation ? latitude : null,
      'lng': shareLocation ? longitude : null,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  String toJson() => jsonEncode(toMap());

  factory SharedDataPayload.fromJson(String json) {
    final map = jsonDecode(json);
    return SharedDataPayload(
      stateLabel: map['state'] ?? 'Unknown',
      hrv: map['hrv'] ?? 0.0,
      gsr: map['gsr'] ?? 0.0,
      temp: map['temp'] ?? 0.0,
      recentNote: map['note'] ?? '',
      latitude: map['lat'],
      longitude: map['lng'],
      shareBiometrics: map['hrv'] != null,
      shareNote: map['note'] != null,
      shareLocation: map['lat'] != null,
    );
  }
}