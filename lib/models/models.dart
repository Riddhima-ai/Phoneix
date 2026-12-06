class WasteListing {
  final String listingId;
  final String materialName;
  final String category;
  final double quantity;
  final String unit;
  final String condition;
  final String location;
  final String ownerId;
  final String status;

  const WasteListing({
    required this.listingId,
    required this.materialName,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.condition,
    required this.location,
    required this.ownerId,
    this.status = 'active',
  });
}

class Buyer {
  final String buyerId;
  final String companyName;
  final String requiredMaterial;
  final double requiredQuantity;
  final String location;
  final String materialCondition;

  const Buyer({
    required this.buyerId,
    required this.companyName,
    required this.requiredMaterial,
    required this.requiredQuantity,
    required this.location,
    required this.materialCondition,
  });
}

class TransactionRecord {
  final String transactionId;
  final String material;
  final String buyer;
  final String status;
  final double quantity;

  const TransactionRecord({
    required this.transactionId,
    required this.material,
    required this.buyer,
    required this.status,
    required this.quantity,
  });
}
