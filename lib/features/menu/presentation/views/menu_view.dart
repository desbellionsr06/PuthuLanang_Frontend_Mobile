import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../state/app_state.dart';
import '../../../../utils/validators.dart';
import '../../../../widgets/animated_press_wrapper.dart';
import '../../../../widgets/entrance_motion.dart';
import '../../../../widgets/floating_cart_bar.dart';
import '../../../../widgets/menu_card.dart';
import '../viewmodels/menu_view_model.dart';

class MenuView extends StatefulWidget {
  final AppState state;
  final MenuViewModel? viewModel;

  const MenuView({
    super.key,
    required this.state,
    this.viewModel,
  });

  @override
  State<MenuView> createState() => _MenuViewState();
}

class _MenuViewState extends State<MenuView> {
  late final MenuViewModel _viewModel;
  late final bool _ownsViewModel;

  final TextEditingController aiPromptController = TextEditingController();
  final TextEditingController searchController = TextEditingController();
  final GlobalKey<FormState> _aiFormKey = GlobalKey<FormState>();
  String _categoryFilter = 'Semua';
  MenuSortOption _sortOption = MenuSortOption.recommended;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? getIt<MenuViewModel>();
    widget.state.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    widget.state.removeListener(_onStateChanged);
    aiPromptController.dispose();
    searchController.dispose();
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _requestRecommendation({
    String? customPrompt,
    String? preference,
    int? budget,
  }) async {
    await _viewModel.requestRecommendation(
      query: customPrompt ?? aiPromptController.text.trim(),
      preference: preference ?? '',
      budget: budget,
      token: widget.state.jwtToken,
    );
  }

  void _addRecommendedPackageToCart() {
    final items = _viewModel.aiRecommendation?['items'] as List<dynamic>?;
    if (items == null || items.isEmpty) return;

    int addedCount = 0;
    for (final it in items) {
      final String itemId = it['id']?.toString() ?? '';
      final String itemName =
          (it['nama'] ?? it['name'] ?? '').toString().toLowerCase();
      final int qty = int.tryParse('${it['qty']}') ?? 1;

      final match = widget.state.menu.cast<dynamic>().firstWhere(
            (m) =>
                m.id == itemId ||
                m.name.toString().toLowerCase().contains(itemName) ||
                itemName.contains(m.name.toString().toLowerCase()),
            orElse: () =>
                widget.state.menu.isNotEmpty ? widget.state.menu.first : null,
          );

      if (match != null) {
        for (int q = 0; q < qty; q++) {
          widget.state.add(match);
        }
        addedCount += qty;
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            '✨ $addedCount porsi rekomendasi kami berhasil ditambahkan ke keranjang!'),
        backgroundColor: green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final listBottomPadding =
        (state.totalItems > 0 ? 182.0 : 116.0) + bottomInset;
    _viewModel.setItems(state.menu);

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return Stack(
          children: [
            ListView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, listBottomPadding),
              children: [
                const EntranceMotion(
                  index: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Menu Jajanan Tradisional',
                        style: TextStyle(
                          color: cream,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Resep asli 1935, dikukus dadakan dengan kelapa parut gurih.',
                        style: TextStyle(color: muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                EntranceMotion(
                  index: 1,
                  child: _buildCatalogControls(state),
                ),
                const SizedBox(height: 10),
                EntranceMotion(
                  index: 2,
                  child: _buildAiRecommenderCard(),
                ),
                const SizedBox(height: 16),
                for (var i = 0; i < _viewModel.filteredItems.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: EntranceMotion(
                      index: 3 + i,
                      child: MenuCard(
                        item: _viewModel.filteredItems[i],
                        state: state,
                      ),
                    ),
                  ),
                if (_viewModel.filteredItems.isEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        vertical: 18, horizontal: 14),
                    decoration: BoxDecoration(
                      color: brown2,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: border),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: gold.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: gold.withValues(alpha: 0.28)),
                          ),
                          child: const Icon(Icons.search_off_rounded,
                              color: gold, size: 24),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Menu tidak ditemukan',
                          style: TextStyle(
                              color: cream,
                              fontWeight: FontWeight.bold,
                              fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Coba kata kunci lain atau tampilkan seluruh kategori.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: muted, fontSize: 11),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () {
                            searchController.clear();
                            setState(() => _categoryFilter = 'Semua');
                            _viewModel.clearSearch();
                            _viewModel.setCategoryFilter('Semua');
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: gold,
                            side: const BorderSide(color: gold),
                          ),
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: const Text('Reset Pencarian',
                              style: TextStyle(fontSize: 11)),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            FloatingCartBar(state: state),
          ],
        );
      },
    );
  }

  Widget _buildCatalogControls(AppState state) {
    final categories = _viewModel.categories;
    if (!categories.contains(_categoryFilter)) {
      _categoryFilter = 'Semua';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: brown,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchController,
                  style: const TextStyle(color: cream, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Cari menu atau kategori...',
                    hintStyle: TextStyle(
                      color: muted.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                    prefixIcon: const Icon(Icons.search, color: gold, size: 20),
                    suffixIcon: searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Hapus pencarian',
                            onPressed: () {
                              searchController.clear();
                              _viewModel.clearSearch();
                            },
                            icon:
                                const Icon(Icons.close, color: muted, size: 18),
                          ),
                    filled: true,
                    fillColor: brown2,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: gold),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {});
                    _viewModel.setSearchQuery(value);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Container(
                constraints: const BoxConstraints(maxWidth: 150),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: brown2,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<MenuSortOption>(
                    value: _sortOption,
                    onChanged: (newValue) {
                      if (newValue == null) return;
                      setState(() => _sortOption = newValue);
                      _viewModel.setSortOption(newValue);
                    },
                    items: MenuSortOption.values.map((option) {
                      return DropdownMenuItem(
                        value: option,
                        child: Text(
                          option.label,
                          style: const TextStyle(color: cream, fontSize: 12),
                        ),
                      );
                    }).toList(),
                    dropdownColor: brown2,
                    iconEnabledColor: gold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 7),
              itemBuilder: (_, index) {
                final category = categories[index];
                final selected = category == _categoryFilter;
                return ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _categoryFilter = category);
                    _viewModel.setCategoryFilter(category);
                  },
                  selectedColor: gold,
                  backgroundColor: brown2,
                  side: BorderSide(
                    color: selected ? gold : border,
                  ),
                  labelStyle: TextStyle(
                    color: selected ? brown : cream,
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                  showCheckmark: false,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  visualDensity: VisualDensity.compact,
                );
              },
            ),
          ),
          if (_viewModel.filteredItems.isEmpty) ...[
            const SizedBox(height: 10),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Menu tidak ditemukan. Coba kata kunci atau kategori lain.',
                style: TextStyle(color: muted, fontSize: 11),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAiRecommenderCard() {
    final isAiExpanded = _viewModel.isAiExpanded;
    final loadingAi = _viewModel.loadingAi;
    final aiRecommendation = _viewModel.aiRecommendation;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: brown2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: gold.withValues(alpha: isAiExpanded ? 0.72 : 0.52),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: gold.withValues(alpha: isAiExpanded ? 0.12 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedPressWrapper(
              pressedScale: 0.985,
              borderRadius: BorderRadius.circular(16),
              onTap: _viewModel.toggleAiExpanded,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: gold.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child:
                          const Icon(Icons.auto_awesome, color: gold, size: 20),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Puthu Recommender',
                            style: TextStyle(
                              color: cream,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Bingung pilih? Biarkan kami racikkan paket terbaik',
                            style: TextStyle(color: muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: isAiExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: const Icon(
                        Icons.keyboard_arrow_down,
                        color: gold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (isAiExpanded) ...[
              const Divider(color: border, height: 1),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PILIHAN CEPAT REKOMENDASI:',
                      style: TextStyle(
                          color: gold,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildChip(
                            '🎁 Hampers & Oleh-oleh',
                            () => _requestRecommendation(
                                preference: 'hampers besek hadiah')),
                        _buildChip(
                            '🍯 Manis Legit Aren',
                            () => _requestRecommendation(
                                preference: 'manis gula aren')),
                        _buildChip(
                            '👨‍👩‍👧 Porsi Rame-Rame',
                            () => _requestRecommendation(
                                preference: 'keluarga rame-rame 4 orang')),
                        _buildChip(
                            '💰 Budget < 40rb',
                            () => _requestRecommendation(
                                preference: 'hemat', budget: 40000)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Form(
                      key: _aiFormKey,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: aiPromptController,
                              style:
                                  const TextStyle(color: cream, fontSize: 13),
                              validator: (v) {
                                final text = v?.trim() ?? '';
                                if (text.isEmpty) return null;
                                if (!RegExp(r'[A-Za-z0-9]').hasMatch(text)) {
                                  return 'Permintaan harus berisi huruf atau angka';
                                }
                                return Validators.optionalText(text,
                                    maxLength: 150, fieldName: 'Permintaan');
                              },
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              decoration: InputDecoration(
                                hintText:
                                    'Misal: "Camilan santai 2 orang budget 35rb"',
                                hintStyle: TextStyle(
                                    color: muted.withValues(alpha: 0.6),
                                    fontSize: 12),
                                filled: true,
                                fillColor: brown,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide:
                                        const BorderSide(color: border)),
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide:
                                        const BorderSide(color: border)),
                                focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(color: gold)),
                                errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                        color: Colors.redAccent)),
                                focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                        color: Colors.redAccent)),
                                errorStyle: const TextStyle(
                                    color: Colors.redAccent, fontSize: 11),
                              ),
                              onFieldSubmitted: (val) {
                                if (val.trim().isNotEmpty &&
                                    (_aiFormKey.currentState?.validate() ??
                                        false)) {
                                  _requestRecommendation(customPrompt: val);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          AnimatedPressWrapper(
                            enabled: !loadingAi,
                            child: ElevatedButton(
                              onPressed: loadingAi
                                  ? null
                                  : () {
                                      if (!(_aiFormKey.currentState
                                              ?.validate() ??
                                          false)) {
                                        return;
                                      }
                                      if (aiPromptController.text
                                          .trim()
                                          .isNotEmpty) {
                                        _requestRecommendation(
                                            customPrompt:
                                                aiPromptController.text.trim());
                                      } else {
                                        _requestRecommendation(
                                            preference: 'campur favorit');
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: gold,
                                foregroundColor: brown,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 180),
                                child: loadingAi
                                    ? const SizedBox(
                                        key: ValueKey('ai-send-loading'),
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2, color: brown))
                                    : const Icon(
                                        Icons.send_rounded,
                                        key: ValueKey('ai-send-icon'),
                                        size: 18,
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_viewModel.errorMessage != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _viewModel.errorMessage!,
                        style: const TextStyle(
                            color: Colors.redAccent, fontSize: 11),
                      ),
                    ],
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: loadingAi
                          ? const Padding(
                              key: ValueKey('ai-loading-state'),
                              padding: EdgeInsets.only(top: 16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2, color: gold)),
                                  SizedBox(width: 10),
                                  Text('AI sedang meracik rekomendasi menu...',
                                      style:
                                          TextStyle(color: gold, fontSize: 11)),
                                ],
                              ),
                            )
                          : (aiRecommendation != null
                              ? Padding(
                                  key: ValueKey<String>(
                                    'ai-rec-${aiRecommendation['recommendation_title']}',
                                  ),
                                  padding: const EdgeInsets.only(top: 16),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: brown,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: green.withValues(alpha: 0.5)),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Flexible(
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: green.withValues(
                                                      alpha: 0.2),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  aiRecommendation['ai_tag']
                                                          ?.toString() ??
                                                      'Rekomendasi Terbaik',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                      color: green,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              rupiah((aiRecommendation[
                                                              'total_estimated']
                                                          as num?)
                                                      ?.toInt() ??
                                                  0),
                                              style: const TextStyle(
                                                  color: gold,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 13),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          aiRecommendation[
                                                      'recommendation_title']
                                                  ?.toString() ??
                                              'Paket Pilihan AI',
                                          style: const TextStyle(
                                              color: cream,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          aiRecommendation['reason']
                                                  ?.toString() ??
                                              '',
                                          style: const TextStyle(
                                              color: muted,
                                              fontSize: 11,
                                              height: 1.3),
                                        ),
                                        const SizedBox(height: 10),
                                        const Divider(color: border),
                                        const SizedBox(height: 6),
                                        ...((aiRecommendation['items']
                                                    as List<dynamic>?) ??
                                                [])
                                            .map((it) {
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 4),
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 6,
                                                      vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: brown2,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            4),
                                                  ),
                                                  child: Text('${it['qty']}x',
                                                      style: const TextStyle(
                                                          color: gold,
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.bold)),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                          '${it['nama'] ?? it['name'] ?? ''}',
                                                          style: const TextStyle(
                                                              color: cream,
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold)),
                                                      if (it['alasan'] != null)
                                                        Text('${it['alasan']}',
                                                            style:
                                                                const TextStyle(
                                                                    color:
                                                                        muted,
                                                                    fontSize:
                                                                        10)),
                                                    ],
                                                  ),
                                                ),
                                                Text(
                                                  rupiah(((it['harga'] as num?)
                                                              ?.toInt() ??
                                                          0) *
                                                      ((it['qty'] as num?)
                                                              ?.toInt() ??
                                                          1)),
                                                  style: const TextStyle(
                                                      color: cream,
                                                      fontSize: 11),
                                                ),
                                              ],
                                            ),
                                          );
                                        }),
                                        const SizedBox(height: 12),
                                        SizedBox(
                                          width: double.infinity,
                                          child: AnimatedPressWrapper(
                                            child: ElevatedButton.icon(
                                              onPressed: () {
                                                HapticFeedback.lightImpact();
                                                _addRecommendedPackageToCart();
                                              },
                                              icon: const Icon(
                                                  Icons.add_shopping_cart,
                                                  size: 16),
                                              label: const Text(
                                                  'Tambah Semua ke Keranjang',
                                                  style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold)),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: green,
                                                foregroundColor: Colors.white,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 10),
                                                shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8)),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(
                                  key: ValueKey('ai-empty-state'),
                                )),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildChip(String label, VoidCallback onTap) {
    return AnimatedPressWrapper(
      pressedScale: 0.94,
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: brown,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border),
        ),
        child: Text(
          label,
          style: const TextStyle(color: cream, fontSize: 11),
        ),
      ),
    );
  }
}
