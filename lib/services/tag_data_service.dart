import '../core/models/tag_data.dart';

class TagDataService {
  static void save(TagData data) {
    // TODO: Save to local DB or cloud
    print(
      'Saving tag: ${data.epc}, Name: ${data.name}, Species: ${data.species}',
    );
  }
}
