import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/views/auth_view.dart';
import 'features/menu/presentation/views/home_view.dart';
import 'features/menu/presentation/views/menu_view.dart';
import 'features/menu/presentation/views/story_view.dart';
import 'features/orders/presentation/views/ticket_view.dart';
import 'features/profile/presentation/views/profile_view.dart';
import 'state/app_state.dart';
import 'widgets/floating_nav_bar.dart';

export 'core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setupLocator(); // Inisialisasi GetIt Dependency Injection
  runApp(
    const ProviderScope( // Riverpod State Management Container
      child: PuthuLanangApp(),
    ),
  );
}

class PuthuLanangApp extends StatefulWidget {
  const PuthuLanangApp({super.key});

  @override
  State<PuthuLanangApp> createState() => _PuthuLanangAppState();
}

class _PuthuLanangAppState extends State<PuthuLanangApp> {
  final state = AppState();

  @override
  void initState() {
    super.initState();
    state.restore().then((_) {
      if (kIsWeb) {
        final uri = Uri.base;
        final orderId = uri.queryParameters['order_id'];
        if (orderId != null && orderId.isNotEmpty) {
          unawaited(state.loadInvoiceTicket(orderId));
        }
      }
    });
    state.loadMenu();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Puthu Lanang',
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: brown,
            colorScheme: ColorScheme.fromSeed(
              seedColor: green,
              brightness: Brightness.dark,
            ),
            fontFamily: GoogleFonts.poppins().fontFamily,
            navigationBarTheme: NavigationBarThemeData(
              height: 64,
              backgroundColor: brown2,
              indicatorColor: green.withValues(alpha: 0.25),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const TextStyle(
                    color: gold,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  );
                }
                return const TextStyle(
                  color: muted,
                  fontSize: 10,
                );
              }),
              iconTheme: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const IconThemeData(color: gold, size: 22);
                }
                return const IconThemeData(color: cream, size: 20);
              }),
            ),
          ),
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);
            final clampedMediaQuery = mediaQuery.copyWith(
              textScaler: mediaQuery.textScaler.clamp(
                minScaleFactor: 0.85,
                maxScaleFactor: 1.15,
              ),
            );

            return MediaQuery(
              data: clampedMediaQuery,
              child: ColoredBox(
                color: const Color(0xFF120B08),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
              ),
            );
          },
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: !state.isRestored
                ? const Scaffold(
                    key: ValueKey('app-restoring'),
                    backgroundColor: brown,
                    body: Center(
                      child: CircularProgressIndicator(color: green),
                    ),
                  )
                : (state.loggedIn
                    ? MainShell(key: const ValueKey('app-main-shell'), state: state)
                    : AuthView(key: const ValueKey('app-auth-view'), state: state)),
          ),
        );
      },
    );
  }
}

class MainShell extends StatelessWidget {
  final AppState state;

  const MainShell({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeView(key: const ValueKey<int>(0), state: state),
      MenuView(key: const ValueKey<int>(1), state: state),
      StoryView(key: ValueKey<int>(2), state: state),
      TicketView(key: const ValueKey<int>(3), state: state),
      ProfileView(key: const ValueKey<int>(4), state: state),
    ];

    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 230),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            final slideAnimation = Tween<Offset>(
              begin: const Offset(0, 0.025),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
            );
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: slideAnimation,
                child: child,
              ),
            );
          },
          child: pages[state.tab],
        ),
      ),
      bottomNavigationBar: FloatingNavBar(
        currentIndex: state.tab,
        onTabSelected: (i) {
          // Jika pengguna memilih tab Pesanan (3) atau Profil (4) tetapi belum login,
          // arahkan terlebih dahulu ke halaman Auth (Masuk/Daftar).
          if ((i == 3 || i == 4) && !state.loggedIn) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AuthView(
                  state: state,
                ),
              ),
            );
            return;
          }

          // Memperbarui tab aktif dan memicu pembaruan UI secara langsung
          state.setTab(i);
        },
      ),
    );
  }
}

String rupiah(int n) {
  return 'Rp ${n.toString().replaceAllMapped(
        RegExp(r'(?=(\d{3})+(?!\d))'),
        (m) => '.',
      )}';
}