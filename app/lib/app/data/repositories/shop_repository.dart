import '../models/shop_model.dart';

/// Abstraction for loading shop items and purchasing them from SQL Server.
///
/// Matches `items` and `user_inventory` in `database/snaplingua_v2.sql`.
abstract class ShopRepository {
  Future<ShopData> fetchShop({required int userId});

  Future<ShopData> purchaseItem({
    required int userId,
    required ShopItem item,
  });
}

class InsufficientBalanceException implements Exception {
  const InsufficientBalanceException(this.currency);

  final ShopCurrency currency;
}

class MockShopRepository implements ShopRepository {
  MockShopRepository({ShopData initialData = ShopData.sample})
      : _current = initialData;

  ShopData _current;

  @override
  Future<ShopData> fetchShop({required int userId}) async => _current;

  @override
  Future<ShopData> purchaseItem({
    required int userId,
    required ShopItem item,
  }) async {
    int nextScales = _current.scales;
    int nextGems = _current.gems;

    if (item.currency == ShopCurrency.gems) {
      if (_current.gems < item.price) {
        throw const InsufficientBalanceException(ShopCurrency.gems);
      }
      nextGems -= item.price;
    } else {
      if (_current.scales < item.price) {
        throw const InsufficientBalanceException(ShopCurrency.scales);
      }
      nextScales -= item.price;
    }

    final List<ShopItem> updatedItems = _current.items
        .map((existing) => existing.itemId == item.itemId
            ? existing.copyWith(quantity: existing.quantity + 1)
            : existing)
        .toList();

    _current = _current.copyWith(
      scales: nextScales,
      gems: nextGems,
      items: updatedItems,
    );
    return _current;
  }
}
