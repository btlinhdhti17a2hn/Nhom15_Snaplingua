enum ShopCurrency { scales, gems }

/// Maps directly to `items` + `user_inventory` in `database/snaplingua_v2.sql`.
class ShopItem {
  const ShopItem({
    required this.itemId,
    required this.code,
    required this.name,
    required this.description,
    required this.imageAsset,
    this.costScales,
    this.costGems,
    this.quantity = 0,
    this.showInInventory = true,
  });

  final int itemId;
  final String code;
  final String name;
  final String description;
  final String imageAsset;
  final int? costScales;
  final int? costGems;
  final int quantity;
  final bool showInInventory;

  ShopCurrency get currency =>
      costGems != null ? ShopCurrency.gems : ShopCurrency.scales;

  int get price => costGems ?? costScales ?? 0;

  factory ShopItem.fromJson(Map<String, dynamic> json) {
    final String code = (json['code'] ?? '').toString();
    return ShopItem(
      itemId: _toInt(json['item_id']),
      code: code,
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      imageAsset: (json['image_asset'] ?? _defaultAssetForCode(code)).toString(),
      costScales: json['cost_scales'] == null ? null : _toInt(json['cost_scales']),
      costGems: json['cost_gems'] == null ? null : _toInt(json['cost_gems']),
      quantity: _toInt(json['quantity']),
      showInInventory: json['show_in_inventory'] is bool
          ? json['show_in_inventory'] as bool
          : !code.startsWith('STICKER_'),
    );
  }

  ShopItem copyWith({int? quantity}) {
    return ShopItem(
      itemId: itemId,
      code: code,
      name: name,
      description: description,
      imageAsset: imageAsset,
      costScales: costScales,
      costGems: costGems,
      quantity: quantity ?? this.quantity,
      showInInventory: showInInventory,
    );
  }

  static String _defaultAssetForCode(String code) {
    switch (code) {
      case 'XP_BOOST':
        return 'assets/images/items/xp_boost_fin.png';
      case 'STREAK_FREEZE':
        return 'assets/images/items/streak_freeze.png';
      case 'AURORA_POTION':
        return 'assets/images/items/aurora_potion.png';
      case 'STICKER_OK':
        return 'assets/images/items/sticker_ok.png';
      case 'STICKER_LOVE':
        return 'assets/images/items/sticker_love.png';
      default:
        return 'assets/images/items/xp_boost_fin.png';
    }
  }
}

class ShopData {
  const ShopData({
    required this.scales,
    required this.gems,
    required this.items,
  });

  final int scales;
  final int gems;
  final List<ShopItem> items;

  List<ShopItem> get inventoryItems =>
      items.where((item) => item.showInInventory).toList();

  ShopData copyWith({
    int? scales,
    int? gems,
    List<ShopItem>? items,
  }) {
    return ShopData(
      scales: scales ?? this.scales,
      gems: gems ?? this.gems,
      items: items ?? this.items,
    );
  }

  factory ShopData.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawItems =
        (json['items'] as List<dynamic>?) ?? const [];
    return ShopData(
      scales: _toInt(json['scales']),
      gems: _toInt(json['gems']),
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(ShopItem.fromJson)
          .toList(),
    );
  }

  static const ShopData sample = ShopData(
    scales: 160,
    gems: 2,
    items: [
      ShopItem(
        itemId: 1,
        code: 'XP_BOOST',
        name: 'Vây tăng tốc',
        description: 'Nhân đôi XP nhận được trong 15 phút',
        imageAsset: 'assets/images/items/xp_boost_fin.png',
        costScales: 150,
        quantity: 0,
      ),
      ShopItem(
        itemId: 2,
        code: 'STREAK_FREEZE',
        name: 'Đá băng',
        description: 'Giữ chuỗi streak khi nghỉ 1 ngày',
        imageAsset: 'assets/images/items/streak_freeze.png',
        costScales: 200,
        quantity: 1,
      ),
      ShopItem(
        itemId: 3,
        code: 'AURORA_POTION',
        name: 'Bình cực quang',
        description: 'Tăng 25% XP toàn app trong 24 giờ',
        imageAsset: 'assets/images/items/aurora_potion.png',
        costGems: 2,
        quantity: 0,
      ),
      ShopItem(
        itemId: 4,
        code: 'STICKER_OK',
        name: 'Sticker OK',
        description: 'Dùng sticker trong chat nhóm & bình luận',
        imageAsset: 'assets/images/items/sticker_ok.png',
        costGems: 2,
        quantity: 0,
        showInInventory: false,
      ),
      ShopItem(
        itemId: 5,
        code: 'STICKER_LOVE',
        name: 'Sticker yêu',
        description: 'Dùng sticker trong chat nhóm & bình luận',
        imageAsset: 'assets/images/items/sticker_love.png',
        costGems: 2,
        quantity: 0,
        showInInventory: false,
      ),
    ],
  );
}

int _toInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}
