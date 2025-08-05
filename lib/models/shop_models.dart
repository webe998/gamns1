import '../models/economy_models.dart';

// Shop item model
class ShopItem {
  final String id;
  final String name;
  final String description;
  final ShopCategory category;
  final GiftCardTier tier;
  final int basePointsCost;
  final int currentPointsCost;
  final int valueInINR;
  final String imageUrl;
  final List<String> tags;
  final String brand;
  final bool isActive;
  final int stockQuantity;
  final int maxPurchasesPerUser;
  final ItemAvailability availability;
  final String redemptionInstructions;
  final Map<String, dynamic> metadata;
  final double? saleDiscount;
  final DateTime? saleExpiry;
  final PriceAdjustment? priceAdjustment;

  const ShopItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.tier,
    required this.basePointsCost,
    int? currentPointsCost,
    required this.valueInINR,
    required this.imageUrl,
    this.tags = const [],
    required this.brand,
    this.isActive = true,
    this.stockQuantity = 0,
    this.maxPurchasesPerUser = 1,
    this.availability = ItemAvailability.inStock,
    this.redemptionInstructions = '',
    this.metadata = const {},
    this.saleDiscount,
    this.saleExpiry,
    this.priceAdjustment,
  }) : currentPointsCost = currentPointsCost ?? basePointsCost;

  ShopItem copyWith({
    int? currentPointsCost,
    int? stockQuantity,
    ItemAvailability? availability,
    double? saleDiscount,
    DateTime? saleExpiry,
    PriceAdjustment? priceAdjustment,
  }) {
    return ShopItem(
      id: id,
      name: name,
      description: description,
      category: category,
      tier: tier,
      basePointsCost: basePointsCost,
      currentPointsCost: currentPointsCost ?? this.currentPointsCost,
      valueInINR: valueInINR,
      imageUrl: imageUrl,
      tags: tags,
      brand: brand,
      isActive: isActive,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      maxPurchasesPerUser: maxPurchasesPerUser,
      availability: availability ?? this.availability,
      redemptionInstructions: redemptionInstructions,
      metadata: metadata,
      saleDiscount: saleDiscount ?? this.saleDiscount,
      saleExpiry: saleExpiry ?? this.saleExpiry,
      priceAdjustment: priceAdjustment ?? this.priceAdjustment,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category.toString(),
      'tier': tier.toString(),
      'basePointsCost': basePointsCost,
      'currentPointsCost': currentPointsCost,
      'valueInINR': valueInINR,
      'imageUrl': imageUrl,
      'tags': tags,
      'brand': brand,
      'isActive': isActive,
      'stockQuantity': stockQuantity,
      'maxPurchasesPerUser': maxPurchasesPerUser,
      'availability': availability.toString(),
      'redemptionInstructions': redemptionInstructions,
      'metadata': metadata,
      'saleDiscount': saleDiscount,
      'saleExpiry': saleExpiry?.millisecondsSinceEpoch,
      'priceAdjustment': priceAdjustment?.toJson(),
    };
  }

  factory ShopItem.fromJson(Map<String, dynamic> json) {
    return ShopItem(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      category: ShopCategory.values.firstWhere(
        (e) => e.toString() == json['category'],
        orElse: () => ShopCategory.giftCard,
      ),
      tier: GiftCardTier.values.firstWhere(
        (e) => e.toString() == json['tier'],
        orElse: () => GiftCardTier.standard,
      ),
      basePointsCost: json['basePointsCost'] as int,
      currentPointsCost: json['currentPointsCost'] as int,
      valueInINR: json['valueInINR'] as int,
      imageUrl: json['imageUrl'] as String,
      tags: List<String>.from(json['tags'] as List),
      brand: json['brand'] as String,
      isActive: json['isActive'] as bool,
      stockQuantity: json['stockQuantity'] as int,
      maxPurchasesPerUser: json['maxPurchasesPerUser'] as int,
      availability: ItemAvailability.values.firstWhere(
        (e) => e.toString() == json['availability'],
        orElse: () => ItemAvailability.inStock,
      ),
      redemptionInstructions: json['redemptionInstructions'] as String,
      metadata: Map<String, dynamic>.from(json['metadata'] as Map),
      saleDiscount: json['saleDiscount'] as double?,
      saleExpiry: json['saleExpiry'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(json['saleExpiry'] as int)
          : null,
      priceAdjustment: json['priceAdjustment'] != null
          ? PriceAdjustment.fromJson(json['priceAdjustment'] as Map<String, dynamic>)
          : null,
    );
  }

  // Calculated properties
  int get finalPrice {
    int price = currentPointsCost;
    
    // Apply sale discount if active
    if (isOnSale) {
      price = (price * (1 - saleDiscount!)).round();
    }
    
    return price;
  }

  bool get isOnSale => 
      saleDiscount != null && 
      saleExpiry != null && 
      DateTime.now().isBefore(saleExpiry!);

  double get pointsPerRupee => valueInINR > 0 ? finalPrice / valueInINR : 0.0;

  String get availabilityText {
    switch (availability) {
      case ItemAvailability.inStock:
        return 'In Stock';
      case ItemAvailability.limitedStock:
        return 'Limited Stock';
      case ItemAvailability.outOfStock:
        return 'Out of Stock';
      case ItemAvailability.preOrder:
        return 'Pre-Order';
    }
  }

  String get categoryDisplayName {
    switch (category) {
      case ShopCategory.giftCard:
        return 'Gift Card';
      case ShopCategory.digitalWallet:
        return 'Digital Wallet';
      case ShopCategory.food:
        return 'Food & Dining';
      case ShopCategory.entertainment:
        return 'Entertainment';
      case ShopCategory.powerUp:
        return 'Power-up';
      case ShopCategory.cosmetic:
        return 'Cosmetic';
    }
  }

  String get tierDisplayName {
    switch (tier) {
      case GiftCardTier.basic:
        return 'Basic';
      case GiftCardTier.standard:
        return 'Standard';
      case GiftCardTier.premium:
        return 'Premium';
      case GiftCardTier.exclusive:
        return 'Exclusive';
    }
  }

  String get priceDisplayText {
    if (isOnSale) {
      return '$finalPrice pts (${(saleDiscount! * 100).toStringAsFixed(0)}% off)';
    }
    
    if (priceAdjustment != null && priceAdjustment!.multiplier != 1.0) {
      return '$finalPrice pts ${priceAdjustment!.priceChangeDescription}';
    }
    
    return '$finalPrice pts';
  }

  int get discountAmount => isOnSale ? currentPointsCost - finalPrice : 0;

  bool get isPopular => tags.contains('popular');
  bool get isNew => tags.contains('new');
  bool get isExclusive => tags.contains('exclusive');

  String get stockStatusText {
    if (stockQuantity <= 0) return 'Out of Stock';
    if (stockQuantity <= 10) return 'Only $stockQuantity left';
    return 'In Stock';
  }

  bool get canPurchase => 
      isActive && 
      availability != ItemAvailability.outOfStock && 
      stockQuantity > 0;
}

// Purchase model
class Purchase {
  final String id;
  final String itemId;
  final String itemName;
  final int pointsCost;
  final int originalPrice;
  final DateTime purchaseDate;
  final PurchaseStatus status;
  final String redemptionCode;
  final DateTime? expiryDate;
  final Map<String, dynamic> metadata;

  const Purchase({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.pointsCost,
    required this.originalPrice,
    required this.purchaseDate,
    required this.status,
    required this.redemptionCode,
    this.expiryDate,
    this.metadata = const {},
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'itemId': itemId,
      'itemName': itemName,
      'pointsCost': pointsCost,
      'originalPrice': originalPrice,
      'purchaseDate': purchaseDate.millisecondsSinceEpoch,
      'status': status.toString(),
      'redemptionCode': redemptionCode,
      'expiryDate': expiryDate?.millisecondsSinceEpoch,
      'metadata': metadata,
    };
  }

  factory Purchase.fromJson(Map<String, dynamic> json) {
    return Purchase(
      id: json['id'] as String,
      itemId: json['itemId'] as String,
      itemName: json['itemName'] as String,
      pointsCost: json['pointsCost'] as int,
      originalPrice: json['originalPrice'] as int,
      purchaseDate: DateTime.fromMillisecondsSinceEpoch(json['purchaseDate'] as int),
      status: PurchaseStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
        orElse: () => PurchaseStatus.completed,
      ),
      redemptionCode: json['redemptionCode'] as String,
      expiryDate: json['expiryDate'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(json['expiryDate'] as int)
          : null,
      metadata: Map<String, dynamic>.from(json['metadata'] as Map),
    );
  }

  bool get hasRedemptionCode => redemptionCode.isNotEmpty;
  
  bool get isExpired => 
      expiryDate != null && DateTime.now().isAfter(expiryDate!);

  bool get isExpiringSoon => 
      expiryDate != null && 
      DateTime.now().add(const Duration(days: 30)).isAfter(expiryDate!);

  int get discountAmount => originalPrice - pointsCost;
  
  double get discountPercentage => 
      originalPrice > 0 ? (discountAmount / originalPrice) * 100 : 0.0;

  String get statusDisplayText {
    switch (status) {
      case PurchaseStatus.pending:
        return 'Processing';
      case PurchaseStatus.completed:
        return 'Completed';
      case PurchaseStatus.failed:
        return 'Failed';
      case PurchaseStatus.refunded:
        return 'Refunded';
    }
  }

  String get expiryDisplayText {
    if (expiryDate == null) return 'No Expiry';
    
    final now = DateTime.now();
    final difference = expiryDate!.difference(now);
    
    if (difference.isNegative) return 'Expired';
    
    if (difference.inDays > 0) {
      return '${difference.inDays} days remaining';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours remaining';
    } else {
      return 'Expires soon';
    }
  }
}

// Purchase result model
class PurchaseResult {
  final bool success;
  final String message;
  final ShopItem? item;
  final Purchase? purchase;
  final int? pointsSpent;
  final int? requiredPoints;

  const PurchaseResult({
    required this.success,
    required this.message,
    this.item,
    this.purchase,
    this.pointsSpent,
    this.requiredPoints,
  });

  bool get hasError => !success;
  bool get needsMorePoints => requiredPoints != null;
}

// Shop recommendation model
class ShopRecommendation {
  final String title;
  final String description;
  final List<ShopItem> items;
  final RecommendationPriority priority;
  final String reason;

  const ShopRecommendation({
    required this.title,
    required this.description,
    required this.items,
    required this.priority,
    required this.reason,
  });

  String get priorityText {
    switch (priority) {
      case RecommendationPriority.high:
        return 'High Priority';
      case RecommendationPriority.medium:
        return 'Recommended';
      case RecommendationPriority.low:
        return 'Consider';
    }
  }

  String get reasonText {
    switch (reason) {
      case 'affordable':
        return 'Within your budget';
      case 'on_sale':
        return 'Limited time offer';
      case 'popular':
        return 'Popular choice';
      case 'user_preference':
        return 'Based on your interests';
      case 'premium':
        return 'High value reward';
      default:
        return reason;
    }
  }
}

// Shop statistics model
class ShopStats {
  final int totalPurchases;
  final int totalPointsSpent;
  final int recentPurchases30Days;
  final int avgTransactionValue;
  final Map<ShopCategory, int> categorySpending;
  final List<TopSellingItem> topSellingItems;
  final int totalActiveItems;
  final int itemsOnSale;
  final DateTime lastUpdated;

  const ShopStats({
    required this.totalPurchases,
    required this.totalPointsSpent,
    required this.recentPurchases30Days,
    required this.avgTransactionValue,
    required this.categorySpending,
    required this.topSellingItems,
    required this.totalActiveItems,
    required this.itemsOnSale,
    required this.lastUpdated,
  });

  factory ShopStats.empty() {
    return ShopStats(
      totalPurchases: 0,
      totalPointsSpent: 0,
      recentPurchases30Days: 0,
      avgTransactionValue: 0,
      categorySpending: {},
      topSellingItems: [],
      totalActiveItems: 0,
      itemsOnSale: 0,
      lastUpdated: DateTime.now(),
    );
  }

  String get spendingTrend {
    if (recentPurchases30Days > totalPurchases * 0.5) return 'Increasing';
    if (recentPurchases30Days < totalPurchases * 0.2) return 'Decreasing';
    return 'Stable';
  }

  ShopCategory? get favoriteCategory {
    if (categorySpending.isEmpty) return null;
    
    return categorySpending.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }
}

// Top selling item model
class TopSellingItem {
  final String itemId;
  final int salesCount;

  const TopSellingItem(this.itemId, this.salesCount);
}

// Shop overview model
class ShopOverview {
  final int totalItems;
  final int availableItems;
  final int featuredItemsCount;
  final int saleItemsCount;
  final int totalValueAvailable;
  final DateTime lastStockUpdate;
  final int categories;

  const ShopOverview({
    required this.totalItems,
    required this.availableItems,
    required this.featuredItemsCount,
    required this.saleItemsCount,
    required this.totalValueAvailable,
    required this.lastStockUpdate,
    required this.categories,
  });

  double get availabilityRate => 
      totalItems > 0 ? (availableItems / totalItems) * 100 : 0.0;

  String get stockStatus {
    if (availabilityRate >= 90) return 'Well Stocked';
    if (availabilityRate >= 70) return 'Good Stock';
    if (availabilityRate >= 50) return 'Limited Stock';
    return 'Low Stock';
  }

  bool get hasActiveDeals => saleItemsCount > 0;
  
  String get lastUpdateText {
    final now = DateTime.now();
    final difference = now.difference(lastStockUpdate);
    
    if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else {
      return '${difference.inMinutes} minutes ago';
    }
  }
}

// Gift card template model for easy creation
class GiftCardTemplate {
  final String brand;
  final String name;
  final List<int> denominations;
  final String category;
  final String imageUrl;
  final String description;
  final List<String> tags;
  final String redemptionInstructions;

  const GiftCardTemplate({
    required this.brand,
    required this.name,
    required this.denominations,
    required this.category,
    required this.imageUrl,
    required this.description,
    required this.tags,
    required this.redemptionInstructions,
  });

  List<ShopItem> generateShopItems({
    required GiftCardTier tier,
    double pointsPerRupee = 20.0,
  }) {
    return denominations.map((value) {
      final pointsCost = (value * pointsPerRupee).round();
      
      return ShopItem(
        id: '${brand.toLowerCase()}_$value',
        name: '$name Gift Card',
        description: '₹$value $name Gift Card - $description',
        category: ShopCategory.values.firstWhere(
          (cat) => cat.toString().toLowerCase().contains(category.toLowerCase()),
          orElse: () => ShopCategory.giftCard,
        ),
        tier: tier,
        basePointsCost: pointsCost,
        valueInINR: value,
        imageUrl: imageUrl,
        tags: [...tags, value <= 100 ? 'basic' : value <= 300 ? 'standard' : 'premium'],
        brand: brand,
        isActive: true,
        stockQuantity: 100,
        maxPurchasesPerUser: value <= 50 ? 20 : value <= 200 ? 10 : 5,
        availability: ItemAvailability.inStock,
        redemptionInstructions: redemptionInstructions,
      );
    }).toList();
  }
}

// Enums
enum ShopCategory {
  giftCard,
  digitalWallet,
  food,
  entertainment,
  powerUp,
  cosmetic,
}

enum ItemAvailability {
  inStock,
  limitedStock,
  outOfStock,
  preOrder,
}

enum PurchaseStatus {
  pending,
  completed,
  failed,
  refunded,
}

// Popular Indian gift card templates
class IndianGiftCardTemplates {
  static final List<GiftCardTemplate> templates = [
    GiftCardTemplate(
      brand: 'Amazon India',
      name: 'Amazon India',
      denominations: [50, 100, 200, 500, 1000],
      category: 'ecommerce',
      imageUrl: 'assets/images/gift_cards/amazon.png',
      description: 'Shop from millions of products on India\'s largest e-commerce platform',
      tags: ['ecommerce', 'popular', 'electronics', 'books'],
      redemptionInstructions: 'Gift card code will be sent to your registered email within 24 hours.',
    ),
    
    GiftCardTemplate(
      brand: 'Flipkart',
      name: 'Flipkart',
      denominations: [50, 100, 200, 500],
      category: 'ecommerce',
      imageUrl: 'assets/images/gift_cards/flipkart.png',
      description: 'India\'s homegrown e-commerce marketplace',
      tags: ['ecommerce', 'indian', 'fashion', 'electronics'],
      redemptionInstructions: 'Gift card will be delivered via email within 48 hours.',
    ),
    
    GiftCardTemplate(
      brand: 'Paytm',
      name: 'Paytm Wallet',
      denominations: [50, 100, 200, 500],
      category: 'digitalWallet',
      imageUrl: 'assets/images/gift_cards/paytm.png',
      description: 'Digital wallet for payments, recharges, and bill payments',
      tags: ['wallet', 'mobile', 'instant', 'upi'],
      redemptionInstructions: 'Wallet top-up will be processed instantly after verification.',
    ),
    
    GiftCardTemplate(
      brand: 'Swiggy',
      name: 'Swiggy',
      denominations: [100, 200, 300, 500],
      category: 'food',
      imageUrl: 'assets/images/gift_cards/swiggy.png',
      description: 'Order your favorite food from thousands of restaurants',
      tags: ['food', 'delivery', 'restaurants'],
      redemptionInstructions: 'Voucher code will be sent via SMS and email within 6 hours.',
    ),
    
    GiftCardTemplate(
      brand: 'BookMyShow',
      name: 'BookMyShow',
      denominations: [200, 300, 500],
      category: 'entertainment',
      imageUrl: 'assets/images/gift_cards/bookmyshow.png',
      description: 'Movies, events, and entertainment booking',
      tags: ['movies', 'events', 'entertainment'],
      redemptionInstructions: 'Voucher code valid for 1 year from date of issue.',
    ),
  ];
}

enum RecommendationPriority {
  low,
  medium,
  high,
}