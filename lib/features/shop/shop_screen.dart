import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/app_state.dart';
import '../../core/theme/app_colors.dart';
import 'models/product_item.dart';

enum ShopSortOption { featured, priceLowHigh, priceHighLow, topRated }

class ShopScreen extends ConsumerStatefulWidget {
  final String? initialCategory;
  final String? initialMake;
  final String? initialType;

  const ShopScreen({
    super.key,
    this.initialCategory,
    this.initialMake,
    this.initialType,
  });

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  ShopSortOption _sortOption = ShopSortOption.featured;
  final Set<String> _selectedCategories = {};
  final Set<String> _selectedBrands = {};

  static const _categories = [
    'Exhaust Systems',
    'Performance Brakes',
    'Suspension & Coilovers',
    'Forged Wheels',
    'Carbon Aerodynamics',
  ];

  static const _brands = [
    'Akrapovič',
    'Brembo',
    'Öhlins',
    'ForgedWorks',
    'CarbonLab',
  ];

  // Replace with your API/repository data source
  static const _catalog = <Product>[
    Product(
      slug: 'akrapovic-titanium-slip-on-cb650r',
      title: 'Titanium Racing Slip-On Exhaust',
      brand: 'Akrapovič',
      category: 'Exhaust Systems',
      vehicleType: 'Motorcycle',
      compatibleMakes: ['Honda', 'Yamaha'],
      retailPrice: 890,
      originalPrice: 1050,
      b2bPrice: 760,
      rating: 4.9,
      reviewCount: 42,
      imageUrl:
          'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?auto=format&fit=crop&w=800&q=80',
    ),
    Product(
      slug: 'brembo-gp4-rs-monoblock-caliper',
      title: 'GP4-RS Monoblock Caliper Kit',
      brand: 'Brembo',
      category: 'Performance Brakes',
      vehicleType: 'Motorcycle',
      compatibleMakes: ['Honda', 'Yamaha', 'Kawasaki'],
      retailPrice: 740,
      originalPrice: 820,
      b2bPrice: 635,
      rating: 4.8,
      reviewCount: 29,
      imageUrl:
          'https://images.unsplash.com/photo-1580273916550-e323be2ae537?auto=format&fit=crop&w=800&q=80',
    ),
    Product(
      slug: 'ohlins-ttx-gp-rear-shock',
      title: 'TTX GP Twin-Tube Coilover Shock',
      brand: 'Öhlins',
      category: 'Suspension & Coilovers',
      vehicleType: 'Car / 4x4',
      compatibleMakes: ['Ford', 'Toyota'],
      retailPrice: 1450,
      b2bPrice: 1240,
      rating: 5.0,
      reviewCount: 18,
      imageUrl:
          'https://images.unsplash.com/photo-1617814076367-b759c7d7e738?auto=format&fit=crop&w=800&q=80',
    ),
    Product(
      slug: 'forgedworks-raptor-17-beadlock',
      title: '17" Forged Beadlock Off-Road Wheel',
      brand: 'ForgedWorks',
      category: 'Forged Wheels',
      vehicleType: 'Car / 4x4',
      compatibleMakes: ['Ford', 'Toyota'],
      retailPrice: 520,
      originalPrice: 600,
      b2bPrice: 440,
      rating: 4.7,
      reviewCount: 31,
      imageUrl:
          'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=800&q=80',
    ),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialCategory != null && widget.initialCategory!.isNotEmpty) {
      _selectedCategories.add(widget.initialCategory!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> _filteredProducts(GarageVehicle? selectedVehicle) {
    final query = _searchQuery.trim().toLowerCase();

    final list = _catalog.where((p) {
      if (query.isNotEmpty &&
          !p.title.toLowerCase().contains(query) &&
          !p.brand.toLowerCase().contains(query)) {
        return false;
      }
      if (_selectedCategories.isNotEmpty &&
          !_selectedCategories.contains(p.category)) {
        return false;
      }
      if (_selectedBrands.isNotEmpty && !_selectedBrands.contains(p.brand)) {
        return false;
      }
      if (selectedVehicle != null && p.vehicleType != selectedVehicle.type) {
        return false;
      }
      if (widget.initialMake != null &&
          widget.initialMake!.isNotEmpty &&
          !p.compatibleMakes.contains(widget.initialMake)) {
        return false;
      }
      return true;
    }).toList();

    switch (_sortOption) {
      case ShopSortOption.priceLowHigh:
        list.sort((a, b) => a.retailPrice.compareTo(b.retailPrice));
      case ShopSortOption.priceHighLow:
        list.sort((a, b) => b.retailPrice.compareTo(a.retailPrice));
      case ShopSortOption.topRated:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case ShopSortOption.featured:
        break;
    }
    return list;
  }

  int get _activeFilterCount =>
      _selectedCategories.length + _selectedBrands.length;

  @override
  Widget build(BuildContext context) {
    final selectedVehicle = ref.watch(selectedVehicleProvider);
    final accountMode = ref.watch(accountModeProvider);
    final products = _filteredProducts(selectedVehicle);
    final viewportWidth = MediaQuery.sizeOf(context).width;

    return SizedBox(
      width: viewportWidth,
      child: Column(
        children: [
          // Search, Sort & Filter Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Search exhausts, brakes, coilovers...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.cardSlate,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: AppColors.borderSlate,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    // Modal Filter Trigger
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: _openFilterSheet,
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: _activeFilterCount > 0
                                  ? AppColors.racingOrange
                                  : AppColors.borderSlate,
                            ),
                          ),
                          icon: const Icon(Icons.tune, size: 18),
                          label: Text(
                            _activeFilterCount > 0
                                ? 'Filters ($_activeFilterCount)'
                                : 'Filters',
                          ),
                        ),
                      ),
                    ),
                    // Sort Dropdown
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: AppColors.cardSlate,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.borderSlate),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<ShopSortOption>(
                          value: _sortOption,
                          dropdownColor: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(10),
                          iconEnabledColor: AppColors.textSecondary,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: ShopSortOption.featured,
                              child: Text(
                                'Sort: Featured',
                                style: TextStyle(color: AppColors.textPrimary),
                              ),
                            ),
                            DropdownMenuItem(
                              value: ShopSortOption.priceLowHigh,
                              child: Text(
                                'Price: Low to High',
                                style: TextStyle(color: AppColors.textPrimary),
                              ),
                            ),
                            DropdownMenuItem(
                              value: ShopSortOption.priceHighLow,
                              child: Text(
                                'Price: High to Low',
                                style: TextStyle(color: AppColors.textPrimary),
                              ),
                            ),
                            DropdownMenuItem(
                              value: ShopSortOption.topRated,
                              child: Text(
                                'Top Rated',
                                style: TextStyle(color: AppColors.textPrimary),
                              ),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _sortOption = val);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 2-Column Product Grid
          Expanded(
            child: products.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.search_off,
                          size: 48,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 8),
                        const Text('No matching parts found'),
                        TextButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                              _selectedCategories.clear();
                              _selectedBrands.clear();
                            });
                          },
                          child: const Text('Reset Filters'),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.64,
                        ),
                    itemCount: products.length,
                    itemBuilder: (context, index) => _ProductGridCard(
                      product: products[index],
                      isB2B: accountMode == AccountMode.wholesaleB2B,
                      onTap: () => context.push(
                        '/product/${products[index].slug}',
                        extra: products[index],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _openFilterSheet() {
    final tempCategories = Set<String>.from(_selectedCategories);
    final tempBrands = Set<String>.from(_selectedBrands);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardSlate,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.7,
            maxChildSize: 0.9,
            builder: (_, scrollController) => Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filter Parts',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setSheetState(() {
                          tempCategories.clear();
                          tempBrands.clear();
                        }),
                        child: const Text('Clear All'),
                      ),
                    ],
                  ),
                  const Divider(color: AppColors.borderSlate),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: [
                        const Text(
                          'Categories',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _categories.map((cat) {
                            final count = _catalog
                                .where((p) => p.category == cat)
                                .length;
                            final selected = tempCategories.contains(cat);
                            return FilterChip(
                              label: Text('$cat ($count)'),
                              selected: selected,
                              selectedColor: AppColors.racingOrange.withValues(
                                alpha: 0.25,
                              ),
                              onSelected: (val) => setSheetState(() {
                                val
                                    ? tempCategories.add(cat)
                                    : tempCategories.remove(cat);
                              }),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Brands',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        ..._brands.map(
                          (brand) => CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(brand),
                            value: tempBrands.contains(brand),
                            activeColor: AppColors.racingOrange,
                            onChanged: (val) => setSheetState(() {
                              (val ?? false)
                                  ? tempBrands.add(brand)
                                  : tempBrands.remove(brand);
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _selectedCategories
                          ..clear()
                          ..addAll(tempCategories);
                        _selectedBrands
                          ..clear()
                          ..addAll(tempBrands);
                      });
                      Navigator.pop(ctx);
                    },
                    child: const Text('Apply Filters'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProductGridCard extends StatelessWidget {
  final Product product;
  final bool isB2B;
  final VoidCallback onTap;

  const _ProductGridCard({
    required this.product,
    required this.isB2B,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activePrice = isB2B ? product.b2bPrice : product.retailPrice;
    final discount = product.discountPercent;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image + Badges
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.15,
                  child: CachedNetworkImage(
                    imageUrl: product.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, _) =>
                        Container(color: AppColors.obsidianBg),
                    errorWidget: (_, _, _) => const Icon(Icons.broken_image),
                  ),
                ),
                if (discount != null)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.crimson,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '-$discount%',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.obsidianBg.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.electricCyan),
                    ),
                    child: Text(
                      product.vehicleType == 'Motorcycle' ? 'MOTO' : 'AUTO',
                      style: const TextStyle(
                        color: AppColors.electricCyan,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Card Details
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.brand.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.electricCyan,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          size: 13,
                          color: AppColors.amber,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${product.rating} (${product.reviewCount})',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '\$${activePrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppColors.racingOrange,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (isB2B) ...[
                          const SizedBox(width: 4),
                          const Text(
                            'B2B',
                            style: TextStyle(
                              color: AppColors.emerald,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ] else if (product.originalPrice != null) ...[
                          const SizedBox(width: 6),
                          Text(
                            '\$${product.originalPrice!.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
