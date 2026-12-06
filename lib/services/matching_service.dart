import '../models/models.dart';
import 'demo_data_service.dart';

class MatchResult {
  final Buyer buyer;
  final int score;
  final List<String> reasons;

  const MatchResult(this.buyer, this.score, this.reasons);
}

class MatchingService {
  List<MatchResult> match(WasteListing listing) {
    final results = <MatchResult>[];
    for (final buyer in DemoDataService.buyers) {
      final materialScore = _materialScore(
        buyer.requiredMaterial,
        listing.materialName,
      );
      // A buyer with no material relationship is not a meaningful match.
      if (materialScore == 0) continue;
      int score = materialScore;
      final reasons = <String>[];

      if (materialScore == 40) {
        reasons.add('Material matches');
      } else {
        reasons.add('Partial material compatibility');
      }

      final ratio = listing.quantity == 0
          ? 0
          : (listing.quantity < buyer.requiredQuantity
                ? listing.quantity / buyer.requiredQuantity
                : buyer.requiredQuantity / listing.quantity);
      final quantityPoints = (25 * ratio).round();
      score += quantityPoints;
      reasons.add('${(ratio * 100).round()}% quantity compatibility');

      final stateMatch =
          listing.location.split(',').last.trim().toLowerCase() ==
          buyer.location.split(',').last.trim().toLowerCase();
      if (stateMatch) {
        score += 20;
        reasons.add('Same state / regional proximity');
      } else if (listing.location.split(',').first.toLowerCase() ==
          buyer.location.split(',').first.toLowerCase()) {
        score += 20;
        reasons.add('Local proximity');
      } else {
        reasons.add(
          'Location is different; distance is approximate and unverified',
        );
      }

      if (_similarCondition(buyer.materialCondition, listing.condition)) {
        score += 15;
        reasons.add('Condition requirement matches');
      } else {
        score += 0;
        reasons.add('Condition may require processing');
      }
      results.add(MatchResult(buyer, score.clamp(0, 100), reasons));
    }
    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }

  int _materialScore(String a, String b) {
    final x = a.toLowerCase().trim();
    final y = b.toLowerCase().trim();
    if (x == y) return 40;
    final buyerWords = x.split(RegExp(r'\s+'));
    final listingWords = y.split(RegExp(r'\s+'));
    return buyerWords.any((w) => w.length > 3 && listingWords.contains(w))
        ? 24
        : 0;
  }

  bool _similarCondition(String a, String b) {
    final x = a.toLowerCase();
    final y = b.toLowerCase();
    return x == y ||
        (x.contains('dry') && y.contains('dry')) ||
        (x.contains('fresh') && y.contains('fresh')) ||
        (x.contains('sorted') && y.contains('sorted')) ||
        (x.contains('clean') && y.contains('clean'));
  }
}
