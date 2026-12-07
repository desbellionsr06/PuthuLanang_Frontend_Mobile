import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../core/theme/app_theme.dart';

/// Layar Pembayaran Midtrans Snap In-App (WebView) bertema gelap Puthu Lanang.
/// Pada platform non-mobile (Web/Desktop), helper [open] otomatis fallback ke `url_launcher`.
class MidtransPaymentWebView extends StatefulWidget {
  final String paymentUrl;
  final String? orderId;

  const MidtransPaymentWebView({
    super.key,
    required this.paymentUrl,
    this.orderId,
  });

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
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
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
                    'Gagal memuat halaman Midtrans (${error.description}). Periksa koneksi internet Anda.';
              });
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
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
                  fontSize: 16,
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
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
                icon: const Icon(Icons.check_circle_outline, color: green, size: 16),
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
            WebViewWidget(controller: _controller),
            if (_errorMessage != null)
              Container(
                color: brown.withValues(alpha: 0.94),
                padding: const EdgeInsets.all(24),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off_rounded, color: gold, size: 48),
                    const SizedBox(height: 14),
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: cream,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _closeWithResult(false),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: muted,
                            side: const BorderSide(color: border),
                          ),
                          icon: const Icon(Icons.arrow_back, size: 16),
                          label: const Text('Kembali'),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              _errorMessage = null;
                              _progress = 0.0;
                            });
                            _controller.reload();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: green,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: const Text('Muat Ulang'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
