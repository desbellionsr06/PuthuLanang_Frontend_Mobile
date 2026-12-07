import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import '../core/theme/app_theme.dart';

/// Layar Pembayaran Midtrans Snap In-App (WebView) bertema gelap Puthu Lanang.
/// Mendukung Android WebView (DOM Storage, Third-Party Cookies, Mixed Content,
/// Hybrid Composition, & User-Agent mobile Chrome modern) serta fallback `url_launcher`
/// untuk platform non-mobile (Web/Desktop).
class MidtransPaymentWebView extends StatefulWidget {
  final String paymentUrl;
  final String? orderId;

  const MidtransPaymentWebView({
    super.key,
    required this.paymentUrl,
    this.orderId,
  });

  static const String _modernMobileChromeUserAgent =
      'Mozilla/5.0 (Linux; Android 13; Mobile) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/124.0.0.0 Mobile Safari/537.36';

  /// Mengembalikan `true` jika platform mendukung WebView native (Android / iOS).
  static bool get supportsInAppWebView =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Mendeteksi URL callback/finish dari Midtrans Snap untuk menutup WebView otomatis.
  static bool isFinishCallbackUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return false;

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return false;

    final lower = trimmed.toLowerCase();
    final path = uri.path.toLowerCase();
    final status = (uri.queryParameters['transaction_status'] ?? '').toLowerCase();
    final statusCode = uri.queryParameters['status_code'] ?? '';

    if (status == 'settlement' || status == 'capture') {
      return true;
    }

    if (statusCode == '200' &&
        (uri.queryParameters.containsKey('order_id') ||
            status.isNotEmpty ||
            path.contains('finish'))) {
      return true;
    }

    if (path.endsWith('/finish') ||
        path.contains('/payment/finish') ||
        path.contains('/payment/success') ||
        path.contains('/order/finish')) {
      return true;
    }

    if (lower.startsWith('puthulanang://')) {
      return true;
    }

    return false;
  }

  /// Membuka halaman pembayaran Midtrans Snap:
  /// - Android & iOS: di dalam aplikasi melalui [MidtransPaymentWebView].
  /// - Web / Desktop: fallback melalui browser eksternal (`launchUrl`).
  /// Mengembalikan `true` jika proses pembayaran selesai / callback terdeteksi.
  static Future<bool> open(
    BuildContext context, {
    required String paymentUrl,
    String? orderId,
  }) async {
    final cleanUrl = paymentUrl.trim();
    if (cleanUrl.isEmpty) return false;

    if (!supportsInAppWebView) {
      final uri = Uri.tryParse(cleanUrl);
      if (uri != null && await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return true;
      }
      return false;
    }

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => MidtransPaymentWebView(
          paymentUrl: cleanUrl,
          orderId: orderId,
        ),
      ),
    );
    return result ?? false;
  }

  @override
  State<MidtransPaymentWebView> createState() => _MidtransPaymentWebViewState();
}

class _MidtransPaymentWebViewState extends State<MidtransPaymentWebView> {
  late final WebViewController _controller;
  double _progress = 0.0;
  bool _hasClosed = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    // Gunakan AndroidWebViewControllerCreationParams di Android agar
    // DOM Storage & JavaScriptCanOpenWindowsAutomatically aktif penuh.
    final PlatformWebViewControllerCreationParams params =
        WebViewPlatform.instance is AndroidWebViewPlatform
            ? AndroidWebViewControllerCreationParams()
            : const PlatformWebViewControllerCreationParams();

    _controller = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent(MidtransPaymentWebView._modernMobileChromeUserAgent)
      ..setBackgroundColor(brown)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            if (!mounted) return;
            setState(() {
              _progress = (progress / 100.0).clamp(0.0, 1.0);
            });
          },
          onPageStarted: (String url) {
            if (!mounted) return;
            setState(() {
              _errorMessage = null;
            });
            if (MidtransPaymentWebView.isFinishCallbackUrl(url)) {
              _closeWithResult(true);
            }
          },
          onPageFinished: (String url) {
            if (!mounted) return;
            setState(() {
              _progress = 1.0;
            });
            if (MidtransPaymentWebView.isFinishCallbackUrl(url)) {
              _closeWithResult(true);
              return;
            }
            _verifyPageRendered(url);
          },
          onHttpError: (HttpResponseError error) {
            if (!mounted) return;
            final code = error.response?.statusCode;
            if (code != null && code >= 400) {
              setState(() {
                _errorMessage =
                    'Server Midtrans mengembalikan kesalahan HTTP $code. Silakan muat ulang atau buka di browser.';
              });
            }
          },
          onNavigationRequest: (NavigationRequest request) {
            final url = request.url;
            if (MidtransPaymentWebView.isFinishCallbackUrl(url)) {
              _closeWithResult(true);
              return NavigationDecision.prevent;
            }

            // Tangani deep-link aplikasi e-wallet (GoPay, ShopeePay, Dana, OVO, dsb.)
            final uri = Uri.tryParse(url);
            if (uri != null &&
                uri.scheme.isNotEmpty &&
                uri.scheme != 'http' &&
                uri.scheme != 'https' &&
                uri.scheme != 'about' &&
                uri.scheme != 'blob' &&
                uri.scheme != 'data') {
              _launchExternalDeepLink(uri);
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
          onWebResourceError: (WebResourceError error) {
            if (!mounted) return;
            if (error.isForMainFrame ?? true) {
              setState(() {
                _errorMessage =
                    'Gagal memuat halaman Midtrans (${error.description}). Periksa koneksi internet Anda lalu muat ulang.';
              });
            }
          },
        ),
      );

    final platformController = _controller.platform;
    if (platformController is AndroidWebViewController) {
      // AndroidWebViewController sudah mengaktifkan setDomStorageEnabled(true)
      // dan setJavaScriptCanOpenWindowsAutomatically(true) secara internal.
      // Tambahkan konfigurasi penuh agar React SPA Midtrans Snap berjalan di Android 9+.
      platformController.setMediaPlaybackRequiresUserGesture(false);
      platformController.setUseWideViewPort(true);
      platformController.setAllowContentAccess(true);
      platformController.setAllowFileAccess(true);
      platformController.setMixedContentMode(MixedContentMode.alwaysAllow);
      platformController.setOnConsoleMessage((JavaScriptConsoleMessage msg) {
        if (kDebugMode) {
          debugPrint('[MidtransWebView:${msg.level.name}] ${msg.message}');
        }
      });

      final cookieManager = WebViewCookieManager().platform;
      if (cookieManager is AndroidWebViewCookieManager) {
        cookieManager.setAcceptThirdPartyCookies(platformController, true);
      }
    }

    _controller.loadRequest(Uri.parse(widget.paymentUrl));
  }

  /// Mendeteksi apabila React SPA Midtrans gagal merender konten (layar putih kosong)
  /// pada mesin WebView Android lama sehingga pengguna tetap mendapat kartu aksi yang jelas.
  Future<void> _verifyPageRendered(String loadedUrl) async {
    if (!loadedUrl.toLowerCase().contains('midtrans')) return;
    await Future<void>.delayed(const Duration(seconds: 3));
    if (!mounted || _hasClosed || _errorMessage != null) return;

    try {
      final result = await _controller.runJavaScriptReturningResult(
        '(function(){ var b = document.body; if(!b) return 0; return (b.innerText || "").trim().length; })()',
      );
      final textLength = int.tryParse(result.toString().replaceAll('"', '')) ?? 1;
      if (textLength == 0 && mounted && _errorMessage == null) {
        setState(() {
          _errorMessage =
              'Halaman pembayaran Midtrans tidak dapat dirender oleh versi WebView bawaan perangkat ini. Tekan "Muat Ulang" atau lanjutkan melalui browser.';
        });
      }
    } catch (_) {
      // Abaikan jika JS evaluasi belum siap / halaman sedang berpindah
    }
  }

  Future<void> _reloadPage() async {
    if (!mounted) return;
    setState(() {
      _errorMessage = null;
      _progress = 0.0;
    });
    await _controller.reload();
  }

  Future<void> _openInExternalBrowser() async {
    final uri = Uri.tryParse(widget.paymentUrl);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchExternalDeepLink(Uri uri) async {
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      // Abaikan jika aplikasi e-wallet terkait tidak terpasang di perangkat
    }
  }

  void _closeWithResult(bool completed) {
    if (_hasClosed || !mounted) return;
    _hasClosed = true;
    Navigator.pop(context, completed);
  }

  Widget _buildWebView() {
    if (_controller.platform is AndroidWebViewController) {
      // Hybrid Composition mencegah permukaan WebView putih kosong pada Android 9 (API 28)
      return WebViewWidget.fromPlatformCreationParams(
        params: AndroidWebViewWidgetCreationParams
            .fromPlatformWebViewWidgetCreationParams(
          PlatformWebViewWidgetCreationParams(controller: _controller.platform),
          displayWithHybridComposition: true,
        ),
      );
    }
    return WebViewWidget(controller: _controller);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? _) async {
        if (didPop) return;
        if (await _controller.canGoBack()) {
          await _controller.goBack();
        } else {
          _closeWithResult(false);
        }
      },
      child: Scaffold(
        backgroundColor: brown,
        appBar: AppBar(
          backgroundColor: brown2,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded, color: cream),
            tooltip: 'Tutup',
            onPressed: () => _closeWithResult(false),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pembayaran Midtrans',
                style: TextStyle(
                  color: cream,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (widget.orderId != null && widget.orderId!.trim().isNotEmpty)
                Text(
                  widget.orderId!,
                  style: const TextStyle(
                    color: gold,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: gold),
              tooltip: 'Muat Ulang',
              onPressed: _reloadPage,
            ),
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: TextButton.icon(
                onPressed: () => _closeWithResult(true),
                style: TextButton.styleFrom(
                  backgroundColor: green.withValues(alpha: 0.2),
                  foregroundColor: cream,
                  side: const BorderSide(color: green),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                icon: const Icon(Icons.check_circle_outline,
                    color: green, size: 16),
                label: const Text(
                  'Selesai',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(3),
            child: _progress < 1.0
                ? LinearProgressIndicator(
                    value: _progress > 0 ? _progress : null,
                    backgroundColor: border,
                    valueColor: const AlwaysStoppedAnimation<Color>(gold),
                    minHeight: 3,
                  )
                : const SizedBox(height: 3),
          ),
        ),
        body: Stack(
          children: [
            _buildWebView(),
            if (_errorMessage != null)
              Container(
                color: brown.withValues(alpha: 0.96),
                padding: const EdgeInsets.all(24),
                alignment: Alignment.center,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: brown2,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline_rounded,
                          color: gold, size: 46),
                      const SizedBox(height: 12),
                      const Text(
                        'Halaman Pembayaran Gagal Dimuat',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: cream,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: muted,
                          fontSize: 12.5,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _reloadPage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text(
                            'Muat Ulang',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _openInExternalBrowser,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: gold,
                            side: const BorderSide(color: gold),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.open_in_browser, size: 18),
                          label: const Text(
                            'Buka di Browser',
                            style: TextStyle(fontWeight: FontWeight.bold),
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
}
