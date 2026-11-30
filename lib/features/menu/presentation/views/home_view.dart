import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../state/app_state.dart';
import '../../../../widgets/animated_press_wrapper.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/entrance_motion.dart';
import '../../../../widgets/floating_cart_bar.dart';
import '../../../ai_insight/presentation/views/ai_insight_view.dart';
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
    final popular = widget.state.menu.take(4).toList();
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
                child: AppCard(
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: green,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          widget.state.userName.isEmpty
                              ? 'P'
                              : widget.state.userName[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Puthu Lanang',
                              style: TextStyle(
                                color: cream,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              'Mobile Smart Takeaway App',
                              style: TextStyle(
                                color: muted,
                                fontSize: 10,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Gerai Celaket: Antrean ~12 Mnt',
                              style: TextStyle(
                                color: green,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AnimatedPressWrapper(
                        pressedScale: 0.92,
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  NotificationsView(state: widget.state),
                            ),
                          );
                        },
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: brown,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: border),
                              ),
                              child: const Icon(
                                Icons.notifications_none,
                                color: gold,
                                size: 20,
                              ),
                            ),
                            if (widget.state.unreadNotificationCount > 0)
                              Positioned(
                                top: -4,
                                right: -4,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 220),
                                  transitionBuilder: (child, anim) =>
                                      ScaleTransition(scale: anim, child: child),
                                  child: Container(
                                    key: ValueKey<int>(
                                      widget.state.unreadNotificationCount,
                                    ),
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: green,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '${widget.state.unreadNotificationCount}',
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
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Banner Utama Cita Rasa Pusaka
              EntranceMotion(
                index: 1,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        brown2,
                        green.withValues(alpha: .28),
                        brown2,
                      ],
                    ),
                    border: Border.all(color: border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Chip(
                        label: Text('EST. 1935 MALANG'),
                        backgroundColor: gold,
                        labelStyle: TextStyle(
                          color: brown,
                          fontWeight: FontWeight.w900,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Cita Rasa Pusaka\nSejak 1935',
                        style: TextStyle(
                          color: cream,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Dikukus dadakan dalam tabung bambu swang murni dengan harum pandan suji dan gula aren melaka.',
                        style:
                            TextStyle(color: muted, fontSize: 12, height: 1.4),
                      ),
                      const SizedBox(height: 14),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isNarrow = constraints.maxWidth < 280;
                          return Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.start,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              AnimatedPressWrapper(
                                child: ElevatedButton(
                                  onPressed: () {
                                    widget.state.setTab(1);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: green,
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isNarrow ? 12 : 16,
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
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
                                        Text(
                                          '→',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              AnimatedPressWrapper(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    widget.state.setTab(2);
                                  },
                                  icon: const Icon(Icons.menu_book, size: 15),
                                  label: const FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      'Baca Cerita',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: cream,
                                    side: const BorderSide(color: border),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isNarrow ? 10 : 14,
                                      vertical: 10,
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
                    ],
                  ),
                ),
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

              // Kartu Pintasan Cepat Insight AI + GPS
              EntranceMotion(
                index: 3,
                child: AnimatedPressWrapper(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AiInsightView(appState: widget.state),
                      ),
                    );
                  },
                  child: AppCard(
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: green.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.auto_awesome,
                              color: gold, size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Insight Antrean & Menu AI (GPS)',
                                style: TextStyle(
                                    color: cream,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Cek estimasi antrean berbasis lokasi GPS & saran Gemini AI',
                                style: TextStyle(color: muted, fontSize: 10),
                                maxLines: 2,
                                softWrap: true,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.chevron_right, color: gold),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Judul Bagian Menu Populer & Tombol Lihat Semua
              EntranceMotion(
                index: 4,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '✨ Pilihan Menu Populer',
                      style: TextStyle(
                        color: cream,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    AnimatedPressWrapper(
                      pressedScale: 0.94,
                      onTap: () {
                        widget.state.setTab(1);
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                        child: Text(
                          'Lihat Semua →',
                          style: TextStyle(
                            color: gold,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Grid Menu Populer
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: popular.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent: 226,
                ),
                itemBuilder: (c, i) {
                  final m = popular[i];
                  final qtyInCart = widget.state.cart
                      .where((x) => x.item.id == m.id)
                      .fold(0, (s, x) => s + x.quantity);

                  return EntranceMotion(
                    index: 5 + i,
                    child: AnimatedPressWrapper(
                      pressedScale: 0.97,
                      enableHaptic: false,
                      child: AppCard(
                        padding: EdgeInsets.zero,
                        borderColor:
                            qtyInCart > 0 ? green.withValues(alpha: 0.55) : null,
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
                                    height: 100,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        Container(
                                      height: 100,
                                      color: border,
                                      child: const Center(
                                        child: Icon(Icons.image_not_supported,
                                            color: muted),
                                      ),
                                    ),
                                  ),
                                ),
                                if (qtyInCart > 0)
                                  Positioned(
                                    top: 8,
                                    left: 8,
                                    child: AnimatedSwitcher(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      transitionBuilder: (child, anim) =>
                                          ScaleTransition(
                                              scale: anim, child: child),
                                      child: Container(
                                        key: ValueKey<int>(qtyInCart),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: green,
                                          borderRadius:
                                              BorderRadius.circular(10),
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
                                      color:
                                          Colors.black.withValues(alpha: 0.6),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.star,
                                            color: gold, size: 12),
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
                            Padding(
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
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    rupiah(m.price),
                                    style: const TextStyle(
                                      color: gold,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    width: double.infinity,
                                    child: AnimatedPressWrapper(
                                      child: ElevatedButton(
                                        onPressed: () {
                                          HapticFeedback.lightImpact();
                                          setState(() {
                                            widget.state.add(m);
                                          });
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: green,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 6),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                        ),
                                        child: const Text(
                                          '+ Tambah',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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
}

