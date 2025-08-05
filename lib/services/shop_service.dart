import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:math';
import '../models/economy_models.dart';
import '../models/shop_models.dart';
import '../utils/error_handler.dart';

/// Comprehensive shop and redemption system with dynamic pricing
class ShopService with ChangeNotifier {
  // Shop state
  Map<String, ShopItem> _shopItems = {};
  List<String> _featuredItems = [];
  List<String> _saleItems = [];
  Map<String, Purchase> _purchaseHistory = {};
  Map<String, int> _inventory = {};
  ShopStats _stats = ShopStats.empty();
  DateTime _lastStockUpdate = DateTime.now();
  
  // Loading and error state
  bool _isLoading = false;
  String? _error;
  
  // Storage keys
  static const String _shopItemsKey = 'shop_items';
  static const String _featuredItemsKey = 'featured_items';
  static const String _saleItemsKey = 'sale_items';
  static const String _purchaseHistoryKey = 'purchase_history';
  static const String _inventoryKey = 'inventory';
  static const String _lastStockUpdateKey = 'last_stock_update';
  
  // Configuration
  static const Duration stockUpdateInterval = Duration(hours: 12);
  static const int maxFeaturedItems = 6;
  static const int maxSaleItems = 4;
  static const double saleDiscountMin = 0.15; // 15% minimum discount
  static const double saleDiscountMax = 0.40; // 40% maximum discount
  
  // Getters
  Map<String, ShopItem> get shopItems => Map.unmodifiable(_shopItems);
  List<ShopItem> get featuredItems => _featuredItems
      .map((id) => _shopItems[id])
      .where((item) => item != null)
      .cast<ShopItem>()
      .toList();
  List<ShopItem> get saleItems => _saleItems
      .map((id) => _shopItems[id])
      .where((item) => item != null)
      .cast<ShopItem>()
      .toList();
  List<Purchase> get purchaseHistory => _purchaseHistory.values.toList()..sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));
  Map<String, int> get inventory => Map.unmodifiable(_inventory);
  ShopStats get stats => _stats;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  ShopService() {
    _initializeShopService();
  }
  
  Future<void> _initializeShopService() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();
      
      await _loadShopData();
      if (_shopItems.isEmpty) {
        await _generateInitialShopItems();
      }
      await _updateShopState();
      _calculateStats();
      
      _isLoading = false;
      notifyListeners();
    } catch (e, s) {
      _error = 'Failed to initialize shop: ${e.toString()}';
      _isLoading = false;
      ErrorHandler.handleError(e, s, 'ShopService._initializeShopService');
      notifyListeners();
    }
  }
  
  // Load shop items (public method for screen)
  Future<void> loadShopItems() async {
    if (_isLoading) return;
    
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();
      
      await _loadShopData();
      if (_shopItems.isEmpty) {
        await _generateInitialShopItems();
      }
      await _updateShopState();
      _calculateStats();
      
      _isLoading = false;
      notifyListeners();
    } catch (e, s) {
      _error = 'Failed to load shop items: ${e.toString()}';
      _isLoading = false;
      ErrorHandler.handleError(e, s, 'ShopService.loadShopItems');
      notifyListeners();
    }
  }
  
  // Refresh shop items
  Future<void> refreshShopItems() async {
    await _generateInitialShopItems();
    await _updateShopState();
    _calculateStats();
    await _saveShopData();
    notifyListeners();
  }
  
  // Generate initial shop items from templates
  Future<void> _generateInitialShopItems() async {
    _shopItems.clear();
    
    // Generate gift cards from templates
    for (final template in IndianGiftCardTemplates.templates) {
      final items = template.generateShopItems(
        tier: _getRandomTier(),
        pointsPerRupee: _getPointsPerRupeeForTier(_getRandomTier()),
      );
      
      for (final item in items) {
        _shopItems[item.id] = item;
        _inventory[item.id] = item.stockQuantity;
      }
    }
    
    // Add some power-ups and cosmetics
    _addPowerUpItems();
    _addCosmeticItems();
    
    await _saveShopData();
  }
  
  void _addPowerUpItems() {
    final powerUps = [
      ShopItem(
        id: 'powerup_double_points',
        name: 'Double Points',
        description: 'Double your points for the next 3 levels',
        category: ShopCategory.powerUp,
        tier: GiftCardTier.standard,
        basePointsCost: 500,
        valueInINR: 0,
        imageUrl: 'assets/images/powerups/double_points.png',
        brand: 'Game Booster',
        stockQuantity: 999,
        maxPurchasesPerUser: 5,
        tags: ['boost', 'popular'],
        redemptionInstructions: 'Automatically activated after purchase',
      ),
      ShopItem(
        id: 'powerup_extra_time',
        name: 'Extra Time',
        description: 'Get +30 seconds for each question in next level',
        category: ShopCategory.powerUp,
        tier: GiftCardTier.basic,
        basePointsCost: 300,
        valueInINR: 0,
        imageUrl: 'assets/images/powerups/extra_time.png',
        brand: 'Game Booster',
        stockQuantity: 999,
        maxPurchasesPerUser: 10,
        tags: ['boost'],
        redemptionInstructions: 'Automatically activated after purchase',
      ),
    ];
    
    for (final item in powerUps) {
      _shopItems[item.id] = item;
      _inventory[item.id] = item.stockQuantity;
    }
  }
  
  void _addCosmeticItems() {
    final cosmetics = [
      ShopItem(
        id: 'theme_dark_premium',
        name: 'Premium Dark Theme',
        description: 'Elegant dark theme with gold accents',
        category: ShopCategory.cosmetic,
        tier: GiftCardTier.premium,
        basePointsCost: 1000,
        valueInINR: 0,
        imageUrl: 'assets/images/themes/dark_premium.png',
        brand: 'Game Themes',
        stockQuantity: 999,
        maxPurchasesPerUser: 1,
        tags: ['theme', 'premium'],
        redemptionInstructions: 'Theme will be available in settings after purchase',
      ),
      ShopItem(
        id: 'theme_nature',
        name: 'Nature Theme',
        description: 'Refreshing green theme inspired by nature',
        category: ShopCategory.cosmetic,
        tier: GiftCardTier.standard,
        basePointsCost: 750,
        valueInINR: 0,
        imageUrl: 'assets/images/themes/nature.png',
        brand: 'Game Themes',
        stockQuantity: 999,
        maxPurchasesPerUser: 1,
        tags: ['theme'],
        redemptionInstructions: 'Theme will be available in settings after purchase',
      ),
    ];
    
    for (final item in cosmetics) {
      _shopItems[item.id] = item;
      _inventory[item.id] = item.stockQuantity;
    }
  }
  
  GiftCardTier _getRandomTier() {
    final random = Random();
    final tiers = [
      GiftCardTier.basic,
      GiftCardTier.standard,
      GiftCardTier.premium,
      GiftCardTier.exclusive,
    ];
    
    // Weighted random selection (basic more common)
    final weights = [50, 30, 15, 5]; // Percentage chances
    final totalWeight = weights.reduce((a, b) => a + b);
    final randomValue = random.nextInt(totalWeight);
    
    int currentWeight = 0;
    for (int i = 0; i < tiers.length; i++) {
      currentWeight += weights[i];
      if (randomValue < currentWeight) {
        return tiers[i];
      }
    }
    
    return GiftCardTier.standard; // Fallback
  }
  
  double _getPointsPerRupeeForTier(GiftCardTier tier) {
    switch (tier) {
      case GiftCardTier.basic:
        return 18.0; // Slightly better rate
      case GiftCardTier.standard:
        return 20.0; // Standard rate
      case GiftCardTier.premium:
        return 22.0; // Slightly worse rate but premium
      case GiftCardTier.exclusive:
        return 25.0; // Most expensive
    }
  }
  
  // Purchase item workflow
  Future<PurchaseResult> purchaseItem(String itemId) async {
    try {
      final item = _shopItems[itemId];
      if (item == null) {
        return PurchaseResult(
          success: false,
          message: 'Item not found',
        );
      }
      
      // Check availability
      if (!item.canPurchase) {
        return PurchaseResult(
          success: false,
          message: 'Item is not available for purchase',
        );
      }
      
      // Check stock
      final stock = _inventory[itemId] ?? 0;
      if (stock <= 0) {
        return PurchaseResult(
          success: false,
          message: 'Item is out of stock',
        );
      }
      
      // Check user purchase limit
      final userPurchases = _purchaseHistory.values
          .where((p) => p.itemId == itemId && p.status == PurchaseStatus.completed)
          .length;
      
      if (userPurchases >= item.maxPurchasesPerUser) {
        return PurchaseResult(
          success: false,
          message: 'Purchase limit reached for this item',
        );
      }
      
      // Get economy service to check points and make purchase
      // Note: This would need to be injected or accessed via Provider in real implementation
      // For now, we'll simulate the purchase
      
      final purchase = Purchase(
        id: _generatePurchaseId(),
        itemId: itemId,
        itemName: item.name,
        pointsCost: item.finalPrice,
        originalPrice: item.basePointsCost,
        purchaseDate: DateTime.now(),
        status: PurchaseStatus.completed,
        redemptionCode: _generateRedemptionCode(item),
        expiryDate: _calculateExpiryDate(item),
      );
      
      // Update state
      _purchaseHistory[purchase.id] = purchase;
      _inventory[itemId] = stock - 1;
      
      // Update item stock
      if (_inventory[itemId]! <= 0) {
        _shopItems[itemId] = item.copyWith(
          availability: ItemAvailability.outOfStock,
        );
      } else if (_inventory[itemId]! <= 10) {
        _shopItems[itemId] = item.copyWith(
          availability: ItemAvailability.limitedStock,
        );
      }
      
      await _saveShopData();
      _calculateStats();
      notifyListeners();
      
      return PurchaseResult(
        success: true,
        message: 'Purchase successful',
        item: item,
        purchase: purchase,
        pointsSpent: item.finalPrice,
      );
      
    } catch (e, s) {
      ErrorHandler.handleError(e, s, 'ShopService.purchaseItem');
      return PurchaseResult(
        success: false,
        message: 'Purchase failed: ${e.toString()}',
      );
    }
  }
  
  String _generatePurchaseId() {
    return 'purchase_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';
  }
  
  String _generateRedemptionCode(ShopItem item) {
    if (item.category == ShopCategory.giftCard) {
      // Generate a realistic gift card code
      final random = Random();
      final chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
      return List.generate(16, (index) => chars[random.nextInt(chars.length)]).join();
    }
    return '';
  }
  
  DateTime? _calculateExpiryDate(ShopItem item) {
    if (item.category == ShopCategory.giftCard) {
      return DateTime.now().add(const Duration(days: 365)); // 1 year expiry
    } else if (item.category == ShopCategory.powerUp) {
      return DateTime.now().add(const Duration(days: 30)); // 30 days for power-ups
    }
    return null;
  }
  
  // Load and save data methods
  Future<void> _loadShopData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load shop items
      final shopItemsJson = prefs.getString(_shopItemsKey);
      if (shopItemsJson != null) {
        final Map<String, dynamic> itemsMap = json.decode(shopItemsJson);
        _shopItems = itemsMap.map((key, value) => 
            MapEntry(key, ShopItem.fromJson(value as Map<String, dynamic>)));
      }
      
      // Load inventory
      final inventoryJson = prefs.getString(_inventoryKey);
      if (inventoryJson != null) {
        final Map<String, dynamic> inventoryMap = json.decode(inventoryJson);
        _inventory = inventoryMap.map((key, value) => MapEntry(key, value as int));
      }
      
      // Load purchase history
      final purchaseHistoryJson = prefs.getString(_purchaseHistoryKey);
      if (purchaseHistoryJson != null) {
        final Map<String, dynamic> historyMap = json.decode(purchaseHistoryJson);
        _purchaseHistory = historyMap.map((key, value) => 
            MapEntry(key, Purchase.fromJson(value as Map<String, dynamic>)));
      }
      
      // Load other data
      _featuredItems = prefs.getStringList(_featuredItemsKey) ?? [];
      _saleItems = prefs.getStringList(_saleItemsKey) ?? [];
      
      final lastUpdateMillis = prefs.getInt(_lastStockUpdateKey);
      if (lastUpdateMillis != null) {
        _lastStockUpdate = DateTime.fromMillisecondsSinceEpoch(lastUpdateMillis);
      }
      
    } catch (e, s) {
      ErrorHandler.handleError(e, s, 'ShopService._loadShopData');
    }
  }
  
  Future<void> _saveShopData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Save shop items
      final shopItemsJson = _shopItems.map((key, value) => 
          MapEntry(key, value.toJson()));
      await prefs.setString(_shopItemsKey, json.encode(shopItemsJson));
      
      // Save inventory
      await prefs.setString(_inventoryKey, json.encode(_inventory));
      
      // Save purchase history
      final purchaseHistoryJson = _purchaseHistory.map((key, value) => 
          MapEntry(key, value.toJson()));
      await prefs.setString(_purchaseHistoryKey, json.encode(purchaseHistoryJson));
      
      // Save other data
      await prefs.setStringList(_featuredItemsKey, _featuredItems);
      await prefs.setStringList(_saleItemsKey, _saleItems);
      await prefs.setInt(_lastStockUpdateKey, _lastStockUpdate.millisecondsSinceEpoch);
      
    } catch (e, s) {
      ErrorHandler.handleError(e, s, 'ShopService._saveShopData');
    }
  }
  
  Future<void> _updateShopState() async {
    // Update featured items
    _updateFeaturedItems();
    
    // Update sale items
    _updateSaleItems();
    
    // Apply any pending stock updates
    _applyStockUpdates();
  }
  
  void _updateFeaturedItems() {
    final availableItems = _shopItems.values
        .where((item) => item.canPurchase)
        .toList();
    
    availableItems.shuffle(Random());
    _featuredItems = availableItems
        .take(maxFeaturedItems)
        .map((item) => item.id)
        .toList();
  }
  
  void _updateSaleItems() {
    final random = Random();
    final availableItems = _shopItems.values
        .where((item) => item.canPurchase && item.category == ShopCategory.giftCard)
        .toList();
    
    availableItems.shuffle(random);
    _saleItems = availableItems
        .take(maxSaleItems)
        .map((item) => item.id)
        .toList();
    
    // Apply sale discounts
    for (final itemId in _saleItems) {
      final item = _shopItems[itemId];
      if (item != null) {
        final discount = saleDiscountMin + 
            random.nextDouble() * (saleDiscountMax - saleDiscountMin);
        
        _shopItems[itemId] = item.copyWith(
          saleDiscount: discount,
          saleExpiry: DateTime.now().add(const Duration(hours: 24)),
        );
      }
    }
  }
  
  void _applyStockUpdates() {
    // Restock items if needed
    final now = DateTime.now();
    if (now.difference(_lastStockUpdate) > stockUpdateInterval) {
      for (final itemId in _shopItems.keys) {
        final currentStock = _inventory[itemId] ?? 0;
        if (currentStock < 50) {
          _inventory[itemId] = 100; // Restock to 100
        }
      }
      _lastStockUpdate = now;
    }
  }
  
  void _calculateStats() {
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    
    final recentPurchases = _purchaseHistory.values
        .where((p) => p.purchaseDate.isAfter(thirtyDaysAgo))
        .toList();
    
    final totalPointsSpent = recentPurchases
        .fold<int>(0, (sum, p) => sum + p.pointsCost);
    
    final categorySpending = <ShopCategory, int>{};
    for (final purchase in recentPurchases) {
      final item = _shopItems.values
          .firstWhere((item) => item.id == purchase.itemId, 
              orElse: () => _createDummyItem());
      categorySpending[item.category] = 
          (categorySpending[item.category] ?? 0) + purchase.pointsCost;
    }
    
    _stats = ShopStats(
      totalPurchases: _purchaseHistory.length,
      totalPointsSpent: _purchaseHistory.values
          .fold<int>(0, (sum, p) => sum + p.pointsCost),
      recentPurchases30Days: recentPurchases.length,
      avgTransactionValue: recentPurchases.isNotEmpty 
          ? (totalPointsSpent / recentPurchases.length).round() 
          : 0,
      categorySpending: categorySpending,
      topSellingItems: [], // Simplified for now
      totalActiveItems: _shopItems.values.where((item) => item.isActive).length,
      itemsOnSale: _saleItems.length,
      lastUpdated: now,
    );
  }
  
  ShopItem _createDummyItem() {
    return ShopItem(
      id: 'dummy',
      name: 'Unknown Item',
      description: '',
      category: ShopCategory.giftCard,
      tier: GiftCardTier.basic,
      basePointsCost: 0,
      valueInINR: 0,
      imageUrl: '',
      brand: 'Unknown',
    );
  }
}