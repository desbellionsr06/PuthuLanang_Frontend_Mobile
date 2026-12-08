import 'package:flutter/foundation.dart';
import '../../../../models/menu_item.dart';
import '../../../ai_insight/domain/usecases/get_menu_recommendation.dart';
import '../../domain/entities/menu_entity.dart';
import '../../domain/usecases/get_menu_catalog.dart';
import '../../domain/usecases/get_outlets.dart';

/// ViewModel (MVVM + ChangeNotifier) untuk fitur Menu & Beranda.
/// Memanggil Use Cases (GetMenuCatalog, GetOutlets, GetMenuRecommendation).
class MenuViewModel extends ChangeNotifier {
  final GetMenuCatalog _getMenuCatalog;
  final GetOutlets _getOutlets;
  final GetMenuRecommendation _getMenuRecommendation;

  MenuViewModel({
    required GetMenuCatalog getMenuCatalog,
    required GetOutlets getOutlets,
    required GetMenuRecommendation getMenuRecommendation,
  })  : _getMenuCatalog = getMenuCatalog,
        _getOutlets = getOutlets,
        _getMenuRecommendation = getMenuRecommendation;

  List<MenuItem> _items = const [];
  List<OutletEntity> _outlets = const [];
  bool _isLoading = false;
  bool _isAiExpanded = false;
  bool _loadingAi = false;
  Map<String, dynamic>? _aiRecommendation;
  String? _errorMessage;

  String _searchQuery = '';
  String _categoryFilter = 'Semua';
  MenuSortOption _sortOption = MenuSortOption.recommended;

  List<MenuItem> get items => _items;
  List<OutletEntity> get outlets => _outlets;
  bool get isLoading => _isLoading;
  bool get isAiExpanded => _isAiExpanded;
  bool get loadingAi => _loadingAi;
  Map<String, dynamic>? get aiRecommendation => _aiRecommendation;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get categoryFilter => _categoryFilter;
  MenuSortOption get sortOption => _sortOption;

  void toggleAiExpanded() {
    _isAiExpanded = !_isAiExpanded;
    notifyListeners();
  }

  Future<void> loadCatalog() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _getMenuCatalog.execute();
      _outlets = await _getOutlets.execute();
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '').trim();
      _errorMessage = msg.isNotEmpty ? msg : 'Gagal memuat daftar menu.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> requestRecommendation({
    String query = '',
    String preference = '',
    int? budget,
    String? token,
  }) async {
    _loadingAi = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _aiRecommendation = await _getMenuRecommendation.execute(
        query: query,
        preference: preference,
        budget: budget,
        token: token,
      );
      _isAiExpanded = true;
    } on ArgumentError catch (e) {
      _errorMessage = e.message?.toString() ?? 'Permintaan tidak valid.';
    } catch (_) {
      _errorMessage = 'Gagal memuat rekomendasi AI.';
    } finally {
      _loadingAi = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String value) {
    _searchQuery = value.trim().toLowerCase();
    notifyListeners();
  }

  void clearSearch() {
    if (_searchQuery.isEmpty) return;
    _searchQuery = '';
    notifyListeners();
  }

  void setCategoryFilter(String category) {
    _categoryFilter = category;
    notifyListeners();
  }

  void setSortOption(MenuSortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void setItems(List<MenuItem> items) {
    if (_items.length == items.length &&
        _items
            .asMap()
            .entries
            .every((entry) => entry.value.id == items[entry.key].id)) {
      return;
    }
    _items = List.unmodifiable(items);
    notifyListeners();
  }

  List<String> get categories {
    final values = _items
        .map((item) => item.category.trim())
        .where((category) => category.isNotEmpty)
        .toSet()
        .toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return ['Semua', ...values];
  }

  List<MenuItem> get filteredItems {
    var result = _items.where((item) {
      final matchesSearch = _searchQuery.isEmpty ||
          item.name.toLowerCase().contains(_searchQuery) ||
          item.description.toLowerCase().contains(_searchQuery) ||
          item.category.toLowerCase().contains(_searchQuery);
      final matchesCategory =
          _categoryFilter == 'Semua' || item.category == _categoryFilter;
      return matchesSearch && matchesCategory;
    }).toList();

    switch (_sortOption) {
      case MenuSortOption.priceLowToHigh:
        result.sort((a, b) => a.price.compareTo(b.price));
        break;
      case MenuSortOption.priceHighToLow:
        result.sort((a, b) => b.price.compareTo(a.price));
        break;
      case MenuSortOption.rating:
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case MenuSortOption.name:
        result.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case MenuSortOption.recommended:
        break;
    }

    return result;
  }
}

enum MenuSortOption {
  recommended,
  rating,
  priceLowToHigh,
  priceHighToLow,
  name,
}

extension MenuSortOptionLabel on MenuSortOption {
  String get label {
    switch (this) {
      case MenuSortOption.recommended:
        return 'Rekomendasi';
      case MenuSortOption.rating:
        return 'Rating tertinggi';
      case MenuSortOption.priceLowToHigh:
        return 'Harga termurah';
      case MenuSortOption.priceHighToLow:
        return 'Harga termahal';
      case MenuSortOption.name:
        return 'Nama A-Z';
    }
  }
}
