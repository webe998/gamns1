import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/shop_models.dart';
import '../services/shop_service.dart';
import '../services/economy_service.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  ShopCategory _selectedCategory = ShopCategory.giftCard;
  String _searchQuery = '';
  SortOption _sortOption = SortOption.popularity;
  bool _showOnlyAffordable = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: ShopCategory.values.length, vsync: this);
    
    // Load shop data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ShopService>(context, listen: false).loadShopItems();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: _buildAppBar(),
      body: Consumer2<ShopService, EconomyService>(
        builder: (context, shopService, economyService, child) {
          if (shopService.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (shopService.error != null) {
            return _buildErrorState(shopService.error!);
          }

          return Column(
            children: [
              _buildPointsHeader(economyService),
              _buildSearchAndFilters(),
              _buildCategoryTabs(),
              Expanded(
                child: _buildShopContent(shopService, economyService),
              ),
            ],
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        '🛍️ Shop',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      actions: [
        IconButton(
          icon: const Icon(Icons.shopping_cart_outlined),
          onPressed: () => _showPurchaseHistory(),
        ),
        IconButton(
          icon: Icon(_showOnlyAffordable ? Icons.filter_alt : Icons.filter_alt_outlined),
          onPressed: () => setState(() => _showOnlyAffordable = !_showOnlyAffordable),
        ),
      ],
    );
  }

  Widget _buildPointsHeader(EconomyService economyService) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.account_balance_wallet,
            color: Colors.white,
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Available Points',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '${economyService.currentPoints}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _getUserTier(economyService.totalEarnedPoints),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search gift cards...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          const SizedBox(width: 12),
          PopupMenuButton<SortOption>(
            icon: const Icon(Icons.sort),
            onSelected: (value) => setState(() => _sortOption = value),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: SortOption.popularity,
                child: Text('Most Popular'),
              ),
              const PopupMenuItem(
                value: SortOption.priceLowToHigh,
                child: Text('Price: Low to High'),
              ),
              const PopupMenuItem(
                value: SortOption.priceHighToLow,
                child: Text('Price: High to Low'),
              ),
              const PopupMenuItem(
                value: SortOption.newest,
                child: Text('Newest First'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        labelColor: Theme.of(context).colorScheme.primary,
        unselectedLabelColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
        indicator: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        onTap: (index) {
          setState(() {
            _selectedCategory = ShopCategory.values[index];
          });
        },
        tabs: ShopCategory.values.map((category) {
          return Tab(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_getCategoryIcon(category), size: 18),
                  const SizedBox(width: 8),
                  Text(_getCategoryDisplayName(category)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildShopContent(ShopService shopService, EconomyService economyService) {
    final filteredItems = _getFilteredItems(shopService.shopItems.values.toList(), economyService);
    
    if (filteredItems.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () => shopService.refreshShopItems(),
      child: CustomScrollView(
        slivers: [
          // Featured deals section
          if (_selectedCategory == ShopCategory.giftCard)
            _buildFeaturedDeals(filteredItems, economyService),
          
          // Main items grid
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = filteredItems[index];
                  return _buildShopItemCard(
                    item: item,
                    canAfford: economyService.currentPoints >= item.finalPrice,
                    onTap: () => _showItemDetails(item, economyService),
                  );
                },
                childCount: filteredItems.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedDeals(List<ShopItem> items, EconomyService economyService) {
    final dealItems = items.where((item) => item.isOnSale || item.isPopular).take(5).toList();
    
    if (dealItems.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              '🔥 Hot Deals',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(
            height: 180,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: dealItems.length,
              itemBuilder: (context, index) {
                final item = dealItems[index];
                return Container(
                  width: 280,
                  margin: const EdgeInsets.only(right: 12),
                  child: _buildFeaturedDealCard(
                    item: item,
                    onTap: () => _showItemDetails(item, economyService),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildShopItemCard({
    required ShopItem item,
    required bool canAfford,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.card_giftcard,
                    size: 48,
                    color: Colors.grey,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                item.brand,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${item.finalPrice} pts',
                    style: TextStyle(
                      color: canAfford ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Icon(
                    canAfford ? Icons.shopping_cart : Icons.lock,
                    size: 16,
                    color: canAfford ? Colors.green : Colors.grey,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedDealCard({
    required ShopItem item,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                Colors.purple.withOpacity(0.1),
                Colors.blue.withOpacity(0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.brand,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${item.finalPrice} pts',
                      style: const TextStyle(
                        color: Colors.green,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.card_giftcard,
                  size: 30,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 80,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No items found',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your filters or search query',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Oops! Something went wrong',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Provider.of<ShopService>(context, listen: false).loadShopItems();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  List<ShopItem> _getFilteredItems(List<ShopItem> items, EconomyService economyService) {
    var filtered = items.where((item) {
      // Category filter
      if (item.category != _selectedCategory) return false;
      
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!item.name.toLowerCase().contains(query) &&
            !item.brand.toLowerCase().contains(query) &&
            !item.tags.any((tag) => tag.toLowerCase().contains(query))) {
          return false;
        }
      }
      
      // Affordability filter
      if (_showOnlyAffordable && economyService.currentPoints < item.finalPrice) {
        return false;
      }
      
      // Active items only
      return item.isActive && item.canPurchase;
    }).toList();

    // Apply sorting
    switch (_sortOption) {
      case SortOption.priceLowToHigh:
        filtered.sort((a, b) => a.finalPrice.compareTo(b.finalPrice));
        break;
      case SortOption.priceHighToLow:
        filtered.sort((a, b) => b.finalPrice.compareTo(a.finalPrice));
        break;
      case SortOption.popularity:
        filtered.sort((a, b) {
          if (a.isPopular && !b.isPopular) return -1;
          if (!a.isPopular && b.isPopular) return 1;
          return a.finalPrice.compareTo(b.finalPrice);
        });
        break;
      case SortOption.newest:
        filtered.sort((a, b) {
          if (a.isNew && !b.isNew) return -1;
          if (!a.isNew && b.isNew) return 1;
          return a.name.compareTo(b.name);
        });
        break;
    }

    return filtered;
  }

  void _showItemDetails(ShopItem item, EconomyService economyService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Brand: ${item.brand}'),
            Text('Value: ₹${item.valueInINR}'),
            Text('Points: ${item.finalPrice}'),
            if (item.description.isNotEmpty)
              Text('Description: ${item.description}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          if (economyService.currentPoints >= item.finalPrice)
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _purchaseItem(item);
              },
              child: const Text('Purchase'),
            ),
        ],
      ),
    );
  }

  void _purchaseItem(ShopItem item) async {
    final shopService = Provider.of<ShopService>(context, listen: false);
    
    // Show confirmation dialog
    final confirmed = await _showPurchaseConfirmation(item);
    if (!confirmed) return;

    // Process purchase
    final result = await shopService.purchaseItem(item.id);
    
    if (result.success) {
      // Show success message
      _showPurchaseSuccess(result.purchase!);
    } else {
      // Show error message
      _showPurchaseError(result.message);
    }
  }

  Future<bool> _showPurchaseConfirmation(ShopItem item) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Purchase'),
        content: Text('Purchase ${item.name} for ${item.finalPrice} points?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    ) ?? false;
  }

  void _showPurchaseSuccess(Purchase purchase) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Purchase Successful!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 48),
            const SizedBox(height: 16),
            Text('${purchase.itemName} purchased successfully!'),
            if (purchase.hasRedemptionCode) ...[
              const SizedBox(height: 8),
              Text('Code: ${purchase.redemptionCode}'),
            ],
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _showPurchaseError(String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showPurchaseHistory() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const PurchaseHistoryScreen(),
      ),
    );
  }

  String _getUserTier(int totalEarned) {
    if (totalEarned >= 50000) return 'Platinum';
    if (totalEarned >= 20000) return 'Gold';
    if (totalEarned >= 5000) return 'Silver';
    return 'Bronze';
  }

  IconData _getCategoryIcon(ShopCategory category) {
    switch (category) {
      case ShopCategory.giftCard:
        return Icons.card_giftcard;
      case ShopCategory.digitalWallet:
        return Icons.account_balance_wallet;
      case ShopCategory.food:
        return Icons.restaurant;
      case ShopCategory.entertainment:
        return Icons.movie;
      case ShopCategory.powerUp:
        return Icons.flash_on;
      case ShopCategory.cosmetic:
        return Icons.palette;
    }
  }

  String _getCategoryDisplayName(ShopCategory category) {
    switch (category) {
      case ShopCategory.giftCard:
        return 'Gift Cards';
      case ShopCategory.digitalWallet:
        return 'Wallets';
      case ShopCategory.food:
        return 'Food';
      case ShopCategory.entertainment:
        return 'Entertainment';
      case ShopCategory.powerUp:
        return 'Power-ups';
      case ShopCategory.cosmetic:
        return 'Themes';
    }
  }
}

enum SortOption {
  popularity,
  priceLowToHigh,
  priceHighToLow,
  newest,
}

// Purchase history screen
class PurchaseHistoryScreen extends StatelessWidget {
  const PurchaseHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Purchase History'),
      ),
      body: Consumer<ShopService>(
        builder: (context, shopService, child) {
          final purchases = shopService.purchaseHistory;
          
          if (purchases.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80),
                  SizedBox(height: 16),
                  Text('No purchases yet'),
                  Text('Start shopping to see your history here'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: purchases.length,
            itemBuilder: (context, index) {
              final purchase = purchases[index];
              return _buildPurchaseHistoryCard(purchase, context);
            },
          );
        },
      ),
    );
  }

  static Widget _buildPurchaseHistoryCard(Purchase purchase, BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.card_giftcard,
            color: Colors.green,
          ),
        ),
        title: Text(
          purchase.itemName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${purchase.pointsCost} points'),
            Text(
              '${purchase.purchaseDate.day}/${purchase.purchaseDate.month}/${purchase.purchaseDate.year}',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.green,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            purchase.statusDisplayText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        onTap: () => _showPurchaseDetails(purchase, context),
      ),
    );
  }

  static void _showPurchaseDetails(Purchase purchase, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(purchase.itemName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status: ${purchase.statusDisplayText}'),
            Text('Points Spent: ${purchase.pointsCost}'),
            Text('Purchase Date: ${purchase.purchaseDate.day}/${purchase.purchaseDate.month}/${purchase.purchaseDate.year}'),
            if (purchase.hasRedemptionCode)
              Text('Redemption Code: ${purchase.redemptionCode}'),
            if (purchase.expiryDate != null)
              Text('Expires: ${purchase.expiryDisplayText}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}