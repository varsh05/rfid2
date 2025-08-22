import 'package:flutter/foundation.dart';

/// A data model class to represent a single RFID tag.
@immutable
class TagData {
  /// The unique Electronic Product Code (EPC) read from the tag.
  final String epc;

  /// The RSSI (Received Signal Strength Indicator) value.
  final int rssi;

  // --- Dynamic Fields (to be added by the user) ---
  final String? species;
  final String? coordinates;
  final DateTime? dateTagged;
  final String? name;
  final String? age;

  const TagData({
    required this.epc,
    required this.rssi,
    this.species,
    this.coordinates,
    this.dateTagged,
    this.name,
    this.age,
  });

  /// Creates a copy of the TagData instance with updated fields.
  TagData copyWith({
    String? epc,
    int? rssi,
    String? species,
    String? coordinates,
    DateTime? dateTagged,
    String? name,
    String? age,
  }) {
    return TagData(
      epc: epc ?? this.epc,
      rssi: rssi ?? this.rssi,
      species: species ?? this.species,
      coordinates: coordinates ?? this.coordinates,
      dateTagged: dateTagged ?? this.dateTagged,
      name: name ?? this.name,
      age: age ?? this.age,
    );
  }
}
