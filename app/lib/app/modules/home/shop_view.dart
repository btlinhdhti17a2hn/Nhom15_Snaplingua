import 'package:material_ui/material_ui.dart';

import '../../data/models/shop_model.dart';
import '../../data/repositories/shop_repository.dart';
import '../../data/services/api_service.dart';

export '../../data/models/shop_model.dart';
export '../../data/repositories/shop_repository.dart';

class ShopView extends StatefulWidget {
  const ShopView({
    super.key,
    this.userId,
    this.repository,
    this.initialData,
  });

  final int? userId;
  final ShopRepository? repository;
  final ShopData? initialData;

  @override
  State<ShopView> createState() => _ShopViewState();
}

class _ShopViewState extends State<ShopView> {
  static const Color _bgColor = Color(0xFFE5FFFD);
  static const Color _primary = Color(0xFF0088FF);
  static const Color _darkText = Color(0xFF1F2937);
  static const Color _subText = Color(0xFF6B7280);
  static const Color _cardBorder = Color(0xFF68B6EE);
  static const Color _scaleText = Color(0xFF94A3B8);
  static const Color _countText = Color(0xFF7C5CBF);

  late final ShopRepository _repository;
  ShopData? _data;
  bool _isLoading = false;
  bool _isPurchasing = false;
  Object? _error;

  int? get _effectiveUserId {
    final id = widget.userId ?? ApiService.currentUserId;
    if (id == null || id <= 0) return null;
    return id;
  }

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? const ApiShopRepository();
    if (widget.initialData != null) {
      _data = widget.initialData;
    } else {
      _loadShop();
    }
  }

  Future<void> _loadShop() async {
    final int? userId = _effectiveUserId;
    if (userId == null) {
      setState(() {
        _isLoading = false;
        _error = 'Chưa đăng nhập tài khoản.';
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final ShopData result = await _repository.fetchShop(userId: userId);
      if (!mounted) return;
      setState(() {
        _data = result;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _isLoading = false;
      });
    }
  }

  Future<void> _confirmAndBuy(ShopItem item) async {
    if (_isPurchasing || _data == null) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final bool isGem = item.currency == ShopCurrency.gems;
        final String unitName = isGem ? 'kim cương' : 'vảy';
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Column(
            children: [
              Image.asset(
                item.imageAsset,
                width: 82,
                height: 82,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
              const SizedBox(height: 10),
              Text(
                item.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _darkText,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.description,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: _subText),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _currencyIcon(item.currency, size: 22),
                  const SizedBox(width: 6),
                  Text(
                    '${item.price} $unitName',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isGem ? _primary : _darkText,
                    ),
                  ),
                ],
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Hủy',
                style: TextStyle(
                  color: _subText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 10,
                ),
              ),
              child: const Text(
                'Mua ngay',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final int? userId = _effectiveUserId;
    if (userId == null) return;
    setState(() => _isPurchasing = true);
    try {
      final ShopData updated = await _repository.purchaseItem(
        userId: userId,
        item: item,
      );
      if (!mounted) return;
      setState(() {
        _data = updated;
        _isPurchasing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã mua ${item.name}!')),
      );
    } on InsufficientBalanceException catch (e) {
      if (!mounted) return;
      setState(() => _isPurchasing = false);
      final String unit =
          e.currency == ShopCurrency.gems ? 'kim cương' : 'vảy';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bạn không đủ $unit để mua ${item.name}.')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isPurchasing = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _isPurchasing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mua vật phẩm thất bại, thử lại sau.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ShopData? data = _data;
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(data),
            Expanded(child: _buildBody(data)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ShopData? data) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      child: Row(
        children: [
          Material(
            color: Colors.white,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: () => Navigator.of(context).maybePop(),
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 28,
                  color: _darkText,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Cửa hàng',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: _darkText,
              ),
            ),
          ),
          _buildBalanceBadge(
            currency: ShopCurrency.scales,
            amount: data?.scales ?? 0,
          ),
          const SizedBox(width: 14),
          _buildBalanceBadge(
            currency: ShopCurrency.gems,
            amount: data?.gems ?? 0,
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceBadge({
    required ShopCurrency currency,
    required int amount,
  }) {
    final bool isGem = currency == ShopCurrency.gems;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _currencyIcon(currency, size: 28),
        const SizedBox(width: 6),
        Text(
          '$amount',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: isGem ? _primary : _scaleText,
          ),
        ),
      ],
    );
  }

  Widget _buildBody(ShopData? data) {
    if (_isLoading && data == null) {
      return const Center(child: CircularProgressIndicator(color: _primary));
    }
    if (_error != null && data == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Không tải được cửa hàng',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _darkText,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadShop,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    final ShopData shop = data ?? ShopData.sample;
    final List<ShopItem> inventory = shop.inventoryItems;

    return RefreshIndicator(
      color: _primary,
      onRefresh: _loadShop,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.only(bottom: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: Text(
                'Vật phẩm của tôi',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _darkText,
                ),
              ),
            ),
            SizedBox(
              height: 148,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                itemCount: inventory.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (context, index) =>
                    _buildInventoryCard(inventory[index]),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 22, 20, 14),
              child: Text(
                'Mua ngay',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _darkText,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: List.generate(shop.items.length, (index) {
                  final ShopItem item = shop.items[index];
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index == shop.items.length - 1 ? 0 : 14,
                    ),
                    child: _buildShopItemCard(item),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventoryCard(ShopItem item) {
    return Container(
      width: 132,
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Image.asset(
              item.imageAsset,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.card_giftcard_rounded, size: 48),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'x${item.quantity}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _countText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShopItemCard(ShopItem item) {
    final bool isGem = item.currency == ShopCurrency.gems;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _confirmAndBuy(item),
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _cardBorder, width: 1.3),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFFF3FBFF),
                Color(0xFFE9F5FF),
              ],
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 78,
                height: 66,
                child: Image.asset(
                  item.imageAsset,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.card_giftcard_rounded, size: 44),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: _darkText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.description,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.35,
                        color: _subText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _currencyIcon(item.currency, size: 28),
                  const SizedBox(width: 6),
                  Text(
                    '${item.price}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isGem ? _primary : _scaleText,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _currencyIcon(ShopCurrency currency, {required double size}) {
    final String path = currency == ShopCurrency.gems
        ? 'assets/icons/gem.png'
        : 'assets/icons/scale_coin.png';
    return Image.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, _, _) => Icon(
        currency == ShopCurrency.gems
            ? Icons.diamond_rounded
            : Icons.monetization_on_rounded,
        size: size,
        color: currency == ShopCurrency.gems ? _primary : _scaleText,
      ),
    );
  }
}
