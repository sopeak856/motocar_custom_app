import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/app_state.dart';
import '../../core/theme/app_colors.dart';
import 'data/product_repository.dart';
import 'models/product_item.dart';
import 'widgets/product_card.dart';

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

  List<ProductItem> _filteredProducts(
    List<ProductItem> catalog,
    GarageVehicle? selectedVehicle,
  ) {
    final query = _searchQuery.trim().toLowerCase();

    final list = catalog.where((p) {
      if (query.isNotEmpty &&
          !p.title.toLowerCase().contains(query) &&
          !p.brand.toLowerCase().contains(query) &&
          !p.category.toLowerCase().contains(query) &&
          !p.compatibleVehicles.any((v) => v.toLowerCase().contains(query))) {
        return false;
      }
      if (_selectedCategories.isNotEmpty &&
          !_selectedCategories.contains(p.category)) {
        return false;
      }
      if (_selectedBrands.isNotEmpty && !_selectedBrands.contains(p.brand)) {
        return false;
      }
      if (selectedVehicle != null &&
          p.compatibleVehicles.isNotEmpty &&
          !p.compatibleVehicles.any(
            (vehicle) => vehicle.toLowerCase().contains(
              selectedVehicle.name.toLowerCase(),
            ),
          )) {
        return false;
      }
      if (widget.initialMake != null &&
          widget.initialMake!.isNotEmpty &&
          p.compatibleVehicles.isNotEmpty &&
          !p.compatibleVehicles.any(
            (vehicle) => vehicle.toLowerCase().contains(
              widget.initialMake!.toLowerCase(),
            ),
          )) {
        return false;
      }
      return true;
    }).toList();

    switch (_sortOption) {
      case ShopSortOption.priceLowHigh:
        list.sort((a, b) => a.price.compareTo(b.price));
      case ShopSortOption.priceHighLow:
        list.sort((a, b) => b.price.compareTo(a.price));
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
    final productsAsync = ref.watch(apiProductsProvider);
    final categoriesAsync = ref.watch(apiCategoriesProvider);
    final brandsAsync = ref.watch(apiBrandsProvider);
    final catalog = productsAsync.valueOrNull ?? const <ProductItem>[];
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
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
                    hintText: l10n.searchPlaceholder,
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
                    fillColor: colorScheme.surface,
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
                      flex: 4,
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            if (categoriesAsync.hasError ||
                                brandsAsync.hasError) {
                              final error =
                                  categoriesAsync.error ?? brandsAsync.error;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Unable to load filters: $error',
                                  ),
                                ),
                              );
                              return;
                            }
                            final categories = categoriesAsync.valueOrNull;
                            final brands = brandsAsync.valueOrNull;
                            if (categories == null || brands == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Loading product filters...'),
                                ),
                              );
                              return;
                            }
                            _openFilterSheet(
                              catalog,
                              _apiNames(categories, const [
                                'name',
                                'category_name',
                                'title',
                              ]),
                              _apiNames(brands, const [
                                'name',
                                'brand_name',
                                'title',
                              ]),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: colorScheme.surface,
                            minimumSize: const Size.fromHeight(44),
                            maximumSize: const Size.fromHeight(44),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            side: BorderSide(
                              color: _activeFilterCount > 0
                                  ? AppColors.racingOrange
                                  : colorScheme.outlineVariant,
                            ),
                          ),
                          icon: const Icon(Icons.tune, size: 17),
                          label: Text(
                            _activeFilterCount > 0
                                ? l10n.filtersCount(_activeFilterCount)
                                : l10n.filters,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Sort Dropdown
                    Expanded(
                      flex: 6,
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: colorScheme.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: colorScheme.outlineVariant),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<ShopSortOption>(
                            value: _sortOption,
                            isExpanded: true,
                            dropdownColor: colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(10),
                            iconEnabledColor: colorScheme.onSurfaceVariant,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurface,
                            ),
                            items: [
                              DropdownMenuItem(
                                value: ShopSortOption.featured,
                                child: Text(
                                  l10n.sortFeatured,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: colorScheme.onSurface),
                                ),
                              ),
                              DropdownMenuItem(
                                value: ShopSortOption.priceLowHigh,
                                child: Text(
                                  l10n.priceLowToHigh,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: colorScheme.onSurface),
                                ),
                              ),
                              DropdownMenuItem(
                                value: ShopSortOption.priceHighLow,
                                child: Text(
                                  l10n.priceHighToLow,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: colorScheme.onSurface),
                                ),
                              ),
                              DropdownMenuItem(
                                value: ShopSortOption.topRated,
                                child: Text(
                                  l10n.topRated,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: colorScheme.onSurface),
                                ),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) setState(() => _sortOption = val);
                            },
                          ),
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
            child: productsAsync.when(
              data: (items) {
                final products = _filteredProducts(items, selectedVehicle);
                if (products.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.search_off,
                          size: 48,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 8),
                        Text(l10n.noMatchingParts),
                        TextButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                              _selectedCategories.clear();
                              _selectedBrands.clear();
                            });
                          },
                          child: Text(l10n.resetFilters),
                        ),
                      ],
                    ),
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: productGridMainAxisExtent(context),
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    return ProductCard(
                      product: products[index],
                      showDiscountBadge: true,
                      isB2B: accountMode == AccountMode.wholesaleB2B,
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.unableToLoadProducts(error.toString())),
                      TextButton(
                        onPressed: () => ref.invalidate(apiProductsProvider),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openFilterSheet(
    List<ProductItem> catalog,
    List<String> categories,
    List<String> brands,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final tempCategories = Set<String>.from(_selectedCategories);
    final tempBrands = Set<String>.from(_selectedBrands);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colorScheme.surface,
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
                      Text(
                        l10n.filterParts,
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
                        child: Text(l10n.clearAll),
                      ),
                    ],
                  ),
                  Divider(color: Theme.of(ctx).dividerColor),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: [
                        Text(
                          l10n.categories,
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: categories.map((cat) {
                            final selected = tempCategories.contains(cat);
                            final count = catalog
                                .where((p) => p.category == cat)
                                .length;
                            return FilterChip(
                              label: Text('$cat ($count)'),
                              selected: selected,
                              selectedColor: colorScheme.primary.withValues(
                                alpha: 0.16,
                              ),
                              checkmarkColor: colorScheme.primary,
                              onSelected: (val) => setSheetState(() {
                                val
                                    ? tempCategories.add(cat)
                                    : tempCategories.remove(cat);
                              }),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.brands,
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        ...brands.map(
                          (brand) => CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(brand),
                            value: tempBrands.contains(brand),
                            activeColor: colorScheme.primary,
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
                    child: Text(l10n.applyFilters),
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

List<String> _apiNames(List<Map<String, dynamic>> values, List<String> keys) {
  final names = <String>{};
  for (final item in values) {
    for (final key in keys) {
      final value = item[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        names.add(value.toString().trim());
        break;
      }
    }
  }
  return names.toList()..sort();
}
