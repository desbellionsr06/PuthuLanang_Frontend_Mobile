import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../models/menu_item.dart';
import '../../../../state/app_state.dart';
import '../../../../widgets/animated_press_wrapper.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/entrance_motion.dart';
import '../../../../widgets/floating_cart_bar.dart';
import '../../../ai_insight/presentation/views/ai_insight_view.dart';
import '../../../auth/presentation/views/auth_view.dart';
import '../../../profile/presentation/views/notifications_view.dart';

class HomeView extends StatefulWidget {
  final AppState state;

  const HomeView({super.key, required this.state});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  Widget build(BuildContext context) {
    final sortedPopular = [...widget.state.menu]
      ..sort((a, b) => b.rating.compareTo(a.rating));
    final popular = sortedPopular.take(4).toList();
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final scrollBottomPadding =
        (widget.state.totalItems > 0 ? 182.0 : 116.0) + bottomInset;

    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, scrollBottomPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kartu Profil & Indikator Antrean
              EntranceMotion(
                index: 0,
                child: _buildHomeHeader(context),
              ),
              const SizedBox(height: 14),

              // Banner Utama Cita Rasa Pusaka
              EntranceMotion(
                index: 1,
                child: _buildHeroBanner(context),
              ),
              const SizedBox(height: 14),

              // Kartu Lokasi Gerai
              EntranceMotion(
                index: 2,
                child: AppCard(
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: gold),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Gerai Asli Celaket',
                              style: TextStyle(
                                color: cream,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              'Jl. Jaksa Agung Suprapto No. 73',
                              style: TextStyle(color: muted, fontSize: 10),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: green.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                          border:
                              Border.all(color: green.withValues(alpha: 0.4)),
                        ),
                        child: const Text(
                          '17:30 - 21:30',
                          style: TextStyle(
                            color: green,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Rekomendasi Menu & Insight AI + GPS
              EntranceMotion(
                index: 3,
                child: _buildRecommendationSection(context),
              ),
              const SizedBox(height: 20),

              // Judul Bagian Menu Populer & Tombol Lihat Semua
              EntranceMotion(
                index: 4,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pilihan Menu Populer',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: cream,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Jajanan favorit pelanggan hari ini',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedPressWrapper(
                      pressedScale: 0.94,
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        widget.state.setTab(1);
                      },
                      child: const Padding(
                        padding:
                            EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Lihat Semua',
                              style: TextStyle(
                                color: gold,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: gold,
                              size: 14,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Grid Menu Populer
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: popular.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent: 244,
                ),
                itemBuilder: (c, i) {
                  final m = popular[i];
                  final qtyInCart = widget.state.cart
                      .where((x) => x.item.id == m.id)
                      .fold(0, (s, x) => s + x.quantity);

                  return EntranceMotion(
                    index: 5 + i,
                    child: _buildFeaturedMenuCard(m, qtyInCart),
                  );
                },
              ),
            ],
          ),
        ),
        FloatingCartBar(state: widget.state),
      ],
    );
  }

  Widget _buildRecommendationSection(BuildContext context) {
    void openAiInsight() {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AiInsightView(appState: widget.state),
        ),
      );
    }

    return AppCard(
      borderColor: gold.withValues(alpha: 0.32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedPressWrapper(
            borderRadius: BorderRadius.circular(12),
            onTap: openAiInsight,
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: green.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: gold.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: gold,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Flexible(
                            child: Text(
                              'Rekomendasi AI & Antrean GPS',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: cream,
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: gold.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'SMART',
                              style: TextStyle(
                                color: gold,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Cek estimasi antrean langsung berbasis GPS & dapatkan paket menu sesuai selera.',
                        style: TextStyle(
                          color: muted,
                          fontSize: 11,
                          height: 1.35,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: gold,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _recommendationTag(
                icon: Icons.near_me_outlined,
                label: 'Cek Antrean GPS',
                onTap: openAiInsight,
              ),
              _recommendationTag(
                icon: Icons.auto_awesome_outlined,
                label: 'Racikan Paket AI',
                onTap: () => widget.state.setTab(1),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _recommendationTag({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return AnimatedPressWrapper(
      pressedScale: 0.95,
      borderRadius: BorderRadius.circular(99),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: brown,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: gold, size: 13),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: cream,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedMenuCard(MenuItem m, int qtyInCart) {
    return AnimatedPressWrapper(
      pressedScale: 0.97,
      enableHaptic: false,
      child: AppCard(
        padding: EdgeInsets.zero,
        borderColor: qtyInCart > 0 ? green.withValues(alpha: 0.6) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(18),
                  ),
                  child: Image.asset(
                    m.image,
                    height: 102,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 102,
                      color: border,
                      child: const Center(
                        child: Icon(Icons.image_not_supported, color: muted),
                      ),
                    ),
                  ),
                ),
                if (qtyInCart > 0)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, anim) =>
                          ScaleTransition(scale: anim, child: child),
                      child: Container(
                        key: ValueKey<int>(qtyInCart),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: green,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${qtyInCart}x',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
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
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded, color: gold, size: 12),
                        const SizedBox(width: 3),
                        Text(
                          '${m.rating}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: cream,
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      m.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 10.5,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      rupiah(m.price),
                      style: const TextStyle(
                        color: gold,
                        fontWeight: FontWeight.w900,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: qtyInCart == 0
                          ? SizedBox(
                              key: const ValueKey('home-add-btn'),
                              width: double.infinity,
                              child: AnimatedPressWrapper(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    HapticFeedback.lightImpact();
                                    setState(() {
                                      widget.state.add(m);
                                    });
                                  },
                                  icon: const Icon(Icons.add_rounded, size: 15),
                                  label: const Text(
                                    'Tambah',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: green,
                                    foregroundColor: Colors.white,
                                    minimumSize: const Size(0, 34),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : Container(
                              key: const ValueKey('home-qty-stepper'),
                              height: 34,
                              decoration: BoxDecoration(
                                color: brown,
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(
                                  color: green.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      HapticFeedback.selectionClick();
                                      setState(() {
                                        widget.state.remove(m);
                                      });
                                    },
                                    tooltip: 'Kurangi jumlah',
                                    constraints: const BoxConstraints(
                                      minWidth: 34,
                                      minHeight: 34,
                                    ),
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(
                                      Icons.remove_rounded,
                                      color: cream,
                                      size: 16,
                                    ),
                                  ),
                                  Text(
                                    '$qtyInCart',
                                    style: const TextStyle(
                                      color: gold,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      HapticFeedback.lightImpact();
                                      setState(() {
                                        widget.state.add(m);
                                      });
                                    },
                                    tooltip: 'Tambah jumlah',
                                    constraints: const BoxConstraints(
                                      minWidth: 34,
                                      minHeight: 34,
                                    ),
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(
                                      Icons.add_rounded,
                                      color: Color(0xFF66BB6A),
                                      size: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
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

  Widget _buildHeroBanner(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: reduceMotion ? 1.0 : 0.0, end: 1.0),
      duration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      builder: (context, progress, child) {
        final scale = 0.975 + (0.025 * progress);
        return Transform.scale(
          scale: scale,
          alignment: Alignment.center,
          child: Opacity(
            opacity: progress.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    brown2,
                    green.withValues(alpha: 0.24),
                    brown2,
                  ],
                ),
                border: Border.all(
                  color: gold.withValues(alpha: 0.14 + (0.14 * progress)),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.28),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  children: [
                    Positioned(
                      right: -18 + ((1.0 - progress) * 14),
                      top: -18,
                      child: IgnorePointer(
                        child: Icon(
                          Icons.local_fire_department_rounded,
                          size: 132,
                          color: gold.withValues(alpha: 0.06 * progress),
                        ),
                      ),
                    ),
                    child!,
                  ],
                ),
              ),
            ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EntranceMotion(
              index: 1,
              slideOffsetY: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: gold,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      size: 13,
                      color: brown,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'EST. 1935 • MALANG',
                      style: TextStyle(
                        color: brown,
                        fontWeight: FontWeight.w900,
                        fontSize: 10,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const EntranceMotion(
              index: 2,
              slideOffsetY: 10,
              child: Text(
                'Cita Rasa Pusaka\nSejak 1935',
                style: TextStyle(
                  color: cream,
                  fontSize: 23,
                  height: 1.18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const EntranceMotion(
              index: 3,
              slideOffsetY: 10,
              child: Text(
                'Dikukus dadakan dalam tabung bambu pilihan dengan harum pandan suji dan gula aren asli.',
                style: TextStyle(
                  color: muted,
                  fontSize: 12.5,
                  height: 1.45,
                ),
              ),
            ),
            const SizedBox(height: 16),
            EntranceMotion(
              index: 4,
              slideOffsetY: 10,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isNarrow = constraints.maxWidth < 290;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.start,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      AnimatedPressWrapper(
                        child: ElevatedButton(
                          onPressed: () => widget.state.setTab(1),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: green,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 44),
                            padding: EdgeInsets.symmetric(
                              horizontal: isNarrow ? 14 : 18,
                              vertical: 11,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Pesan Takeaway',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(Icons.arrow_forward_rounded, size: 16),
                            ],
                          ),
                        ),
                      ),
                      AnimatedPressWrapper(
                        child: OutlinedButton.icon(
                          onPressed: () => widget.state.setTab(2),
                          icon: const Icon(Icons.menu_book_rounded, size: 16),
                          label: const Text(
                            'Baca Cerita',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: cream,
                            side: BorderSide(
                              color: gold.withValues(alpha: 0.35),
                            ),
                            minimumSize: const Size(0, 44),
                            padding: EdgeInsets.symmetric(
                              horizontal: isNarrow ? 12 : 16,
                              vertical: 11,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _timeGreeting() {
    final hour = DateTime.now().toUtc().add(const Duration(hours: 7)).hour;
    if (hour >= 4 && hour <= 10) return 'Selamat Pagi';
    if (hour >= 11 && hour <= 14) return 'Selamat Siang';
    if (hour >= 15 && hour <= 17) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  String _personalizedGreeting() {
    final trimmed = widget.state.userName.trim();
    if (trimmed.isEmpty) {
      return '${_timeGreeting()}, Sahabat Puthu!';
    }
    final firstName = trimmed.split(RegExp(r'\s+')).first;
    return '${_timeGreeting()}, $firstName!';
  }

  Widget _buildHomeHeader(BuildContext context) {
    final unread = widget.state.unreadNotificationCount;
    final badgeLabel = unread > 9 ? '9+' : '$unread';
    final initial = widget.state.userName.trim().isEmpty
        ? 'P'
        : widget.state.userName.trim()[0].toUpperCase();
    final greeting = _personalizedGreeting();

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: widget.state.loggedIn ? 'Buka profil' : 'Masuk akun',
            child: AnimatedPressWrapper(
              pressedScale: 0.94,
              borderRadius: BorderRadius.circular(22),
              onTap: () {
                if (widget.state.loggedIn) {
                  widget.state.setTab(4);
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AuthView(state: widget.state),
                    ),
                  );
                }
              },
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: green,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: gold.withValues(alpha: 0.45),
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        greeting,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: cream,
                          fontWeight: FontWeight.w900,
                          fontSize: 14.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: gold.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        '1935',
                        style: TextStyle(
                          color: gold,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                const Text(
                  'Puthu Lanang • Smart Takeaway Malang',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: green.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: green.withValues(alpha: 0.35),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.circle,
                        color: Color(0xFF66BB6A),
                        size: 7,
                      ),
                      SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'Gerai Celaket • Antrean ~12 Mnt',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Color(0xFF81C784),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label:
                unread > 0 ? 'Notifikasi, $unread belum dibaca' : 'Notifikasi',
            child: Tooltip(
              message: 'Notifikasi Gerai',
              child: AnimatedPressWrapper(
                pressedScale: 0.92,
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NotificationsView(state: widget.state),
                    ),
                  );
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: brown,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: border),
                      ),
                      child: const Icon(
                        Icons.notifications_outlined,
                        color: gold,
                        size: 21,
                      ),
                    ),
                    if (unread > 0)
                      Positioned(
                        top: -4,
                        right: -4,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          transitionBuilder: (child, anim) =>
                              ScaleTransition(scale: anim, child: child),
                          child: Container(
                            key: ValueKey<int>(unread),
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: green,
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(color: brown2, width: 1.5),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              badgeLabel,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
