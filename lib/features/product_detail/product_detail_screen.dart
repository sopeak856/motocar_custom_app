import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../shop/models/product_item.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final PageController _pageController = PageController();
  int _currentImageIndex = 0;
  int _quantity = 1;
  bool _includePhnomPenhInstall = false;

  late final List<String> _galleryImages = [
    widget.product.imageUrl,
    '${widget.product.imageUrl}?alt=1',
    '${widget.product.imageUrl}?alt=2',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final accountMode = ref.watch(accountModeProvider);
    final selectedVehicle = ref.watch(selectedVehicleProvider);
    final isB2B = accountMode == AccountMode.wholesaleB2B;
    final activeUnitPrice = isB2B ? p.b2bPrice : p.retailPrice;
    final totalPrice =
        (activeUnitPrice * _quantity) + (_includePhnomPenhInstall ? 25.0 : 0.0);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(p.brand, style: const TextStyle(fontSize: 16)),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => context.go('/cart'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image Carousel
                  SizedBox(
                    height: 280,
                    child: Stack(
                      children: [
                        PageView.builder(
                          controller: _pageController,
                          itemCount: _galleryImages.length,
                          onPageChanged: (i) =>
                              setState(() => _currentImageIndex = i),
                          itemBuilder: (_, index) => CachedNetworkImage(
                            imageUrl: _galleryImages[index],
                            fit: BoxFit.cover,
                            placeholder: (_, _) =>
                                Container(color: AppColors.cardSlate),
                            errorWidget: (_, _, _) =>
                                const Icon(Icons.broken_image, size: 48),
                          ),
                        ),
                        Positioned(
                          bottom: 12,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              _galleryImages.length,
                              (index) => AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                width: _currentImageIndex == index ? 20 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: _currentImageIndex == index
                                      ? AppColors.racingOrange
                                      : Colors.white54,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Brand, Category & Fitment Badges
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _Badge(
                              label: p.brand.toUpperCase(),
                              color: AppColors.electricCyan,
                            ),
                            _Badge(
                              label: p.inStock ? 'IN STOCK' : 'PRE-ORDER',
                              color: p.inStock
                                  ? AppColors.emerald
                                  : AppColors.amber,
                            ),
                            if (selectedVehicle != null &&
                                selectedVehicle.type == p.vehicleType)
                              _Badge(
                                label:
                                    'FITS ${selectedVehicle.name.toUpperCase()}',
                                color: AppColors.emerald,
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          p.title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              size: 16,
                              color: AppColors.amber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${p.rating} (${p.reviewCount} verified reviews)',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Retail vs. B2B Wholesale Price Pill
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.cardSlate,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.borderSlate),
                          ),
                          child: Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isB2B ? 'B2B WHOLESALE' : 'RETAIL PRICE',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        '\$${activeUnitPrice.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          color: AppColors.racingOrange,
                                          fontSize: 26,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      if (p.originalPrice != null) ...[
                                        const SizedBox(width: 8),
                                        Text(
                                          '\$${p.originalPrice!.toStringAsFixed(0)}',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey,
                                            decoration:
                                                TextDecoration.lineThrough,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                              const Spacer(),
                              // Wholesale Teaser / Active Pill
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.emerald.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppColors.emerald),
                                ),
                                child: Text(
                                  isB2B
                                      ? 'Partner Rate Active'
                                      : 'B2B Partner: \$${p.b2bPrice.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    color: AppColors.emerald,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // +$25 Phnom Penh Certified Installation Checkbox
                        Card(
                          margin: EdgeInsets.zero,
                          child: CheckboxListTile(
                            value: _includePhnomPenhInstall,
                            activeColor: AppColors.racingOrange,
                            onChanged: (val) => setState(
                              () => _includePhnomPenhInstall = val ?? false,
                            ),
                            title: const Text(
                              'Add Certified Professional Installation (+\$25)',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: const Text(
                              'Fitted at partner workshops in Phnom Penh with torque verification.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Quantity Stepper
                        Row(
                          children: [
                            const Text(
                              'Quantity',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.cardSlate,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.borderSlate,
                                ),
                              ),
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove, size: 18),
                                    onPressed: _quantity > 1
                                        ? () => setState(() => _quantity--)
                                        : null,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      '$_quantity',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add, size: 18),
                                    onPressed: () =>
                                        setState(() => _quantity++),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // 3-Tab Specs View
                        TabBar(
                          controller: _tabController,
                          indicatorColor: AppColors.racingOrange,
                          labelColor: AppColors.racingOrange,
                          unselectedLabelColor: Colors.grey,
                          isScrollable: true,
                          tabAlignment: TabAlignment.start,
                          tabs: const [
                            Tab(text: 'Engineering & Description'),
                            Tab(text: 'Technical Specifications'),
                            Tab(text: 'Air-Freight & Installation'),
                          ],
                        ),
                        SizedBox(
                          height: 190,
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Text(
                                  'Engineered by ${p.brand} for ${p.compatibleMakes.join(", ")} platforms. '
                                  'Designed for direct OEM bolt-on fitment with improved thermal stability and weight reduction.',
                                  style: const TextStyle(height: 1.5),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Column(
                                  children: [
                                    _SpecRow('Category', p.category),
                                    _SpecRow('Platform', p.vehicleType),
                                    _SpecRow(
                                      'Compatible Makes',
                                      p.compatibleMakes.join(', '),
                                    ),
                                    const _SpecRow(
                                      'Warranty',
                                      '24-Month Manufacturer',
                                    ),
                                  ],
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.only(top: 12),
                                child: Text(
                                  '• Express air-freight to Phnom Penh: 5–7 business days.\n'
                                  '• Same-day dispatch for in-stock items ordered before 2:00 PM ICT.\n'
                                  '• Optional +\$25 workshop installation includes dyno/torque check.',
                                  style: TextStyle(height: 1.6),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Sticky Bottom Add-to-Cart Bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            decoration: const BoxDecoration(
              color: AppColors.cardSlate,
              border: Border(top: BorderSide(color: AppColors.borderSlate)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        '\$${totalPrice.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: AppColors.racingOrange,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        final current = ref.read(cartProvider);
                        ref.read(cartProvider.notifier).state = [
                          ...current,
                          CartItem(
                            slug: p.slug,
                            title: p.title,
                            unitPrice: activeUnitPrice,
                            quantity: _quantity,
                            includePhnomPenhInstall: _includePhnomPenhInstall,
                          ),
                        ];
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Added ${p.title} to cart'),
                            action: SnackBarAction(
                              label: 'VIEW CART',
                              onPressed: () => context.go('/cart'),
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add_shopping_cart),
                      label: const Text('Add to Cart'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  final String label;
  final String value;

  const _SpecRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
