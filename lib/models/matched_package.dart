import 'json.dart';

class MatchedPackage {
  final String id, name, label, vendorName, city, imageUrl;
  final num price;
  final int score;
  final bool isWo;
  final List<String> reasons;

  MatchedPackage.fromJson(Map<String, dynamic> j)
    : id = '${j['id']}',
      name = '${j['name']}',
      label = '${j['label'] ?? 'Recommendation by AI'}',
      vendorName = '${asMap(j['vendor'])['storeName'] ?? ''}',
      city = '${asMap(j['vendor'])['city'] ?? ''}',
      imageUrl = assetUrl(j['imageUrl']),
      isWo = asMap(j['vendor'])['isWo'] == true,
      price = asNum(j['price']),
      score = asNum(j['matchScore']).round(),
      reasons = (j['reasons'] as List? ?? []).map((e) => '$e').toList();
}
