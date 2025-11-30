import 'package:flutter/material.dart';
import 'package:quizz_app/constants.dart';
import 'package:quizz_app/models/db_connection.dart'; // Import model Materi
import 'package:webview_flutter/webview_flutter.dart'; // Import webview
import 'package:url_launcher/url_launcher.dart';

class DetailMateriScreen extends StatefulWidget {
  final Materi materi; // Menerima data materi yang dipilih
  const DetailMateriScreen({super.key, required this.materi});

  @override
  State<DetailMateriScreen> createState() => _DetailMateriScreenState();
}

class _DetailMateriScreenState extends State<DetailMateriScreen> {
  late final WebViewController _webViewController;
  bool _isLoading = true; // Status loading untuk WebView
  bool _isManualText = false; // Penanda tipe konten
  String? _loadErrorMessage;
  String? _lastTargetUrl;
  String? _fullFileUrl;

  @override
  void initState() {
    super.initState();

    // Cek apakah ini materi file (PDF/PPT) atau teks manual
    final fileUrl =
        widget.materi.file; // Misal: "1762801000686-file_example_PPT_250kB.ppt"
    print('DetailMateriScreen: fileUrl=$fileUrl');

    if (fileUrl != null && fileUrl.isNotEmpty) {
      // --- KONTEN FILE (PPT/PDF) ---
      _isManualText = false;

      // Bangun URL lengkap ke file di backend
      // Ganti BASE_URL sesuai dengan URL backend Anda
      final String baseUrl =
          'http://145.79.13.180:4000'; // Ganti dengan base URL backend Anda
      // Construct full file URL carefully:
      // - If `fileUrl` is already a full URL (http/https) use it as-is
      // - If it contains a path (has '/'), assume it's a server path like 'files/documents/...' and join with base
      // - Otherwise treat it as a filename and encode only the filename portion
      String fullFileUrl;
      if (fileUrl.startsWith('http://') || fileUrl.startsWith('https://')) {
        fullFileUrl = fileUrl;
      } else if (fileUrl.contains('/')) {
        // Remove leading slash if present and join with base URL without re-encoding slashes
        final cleaned = fileUrl.startsWith('/')
            ? fileUrl.substring(1)
            : fileUrl;
        fullFileUrl = '$baseUrl/$cleaned';
      } else {
        final encodedName = Uri.encodeComponent(fileUrl);
        fullFileUrl = '$baseUrl/files/documents/$encodedName';
      }
      _fullFileUrl = fullFileUrl;

      // If the file is a PDF, open it directly in external browser for reliable preview
      if (fullFileUrl.toLowerCase().endsWith('.pdf')) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          try {
            await launchUrl(
              Uri.parse(fullFileUrl),
              mode: LaunchMode.externalApplication,
            );
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Gagal membuka PDF di browser: $e')),
            );
          }
          if (mounted) Navigator.of(context).pop();
        });
        // Avoid initializing WebView for PDFs
        return;
      }

      print('DetailMateriScreen: fullFileUrl=$fullFileUrl'); // Debug URL

      // Use Google Docs Viewer which handles many document types (PDF, PPT, etc.)
      final String targetUrl = fullFileUrl;
      print('DetailMateriScreen: targetUrl=$targetUrl'); // Debug target URL
      _webViewController = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Colors.white)
        ..setNavigationDelegate(
          NavigationDelegate(
            onWebResourceError: (error) {
              // Tangani error saat WebView memuat
              print('WebView Error: ${error.description}');
              if (mounted) {
                setState(() {
                  _isLoading = false;
                  _loadErrorMessage =
                      'Gagal memuat materi: ${error.description}';
                  // fallback ke tampilan teks jika ada detailMateri
                  _isManualText =
                      (widget.materi.detailMateri != null &&
                      widget.materi.detailMateri!.isNotEmpty);
                });
              }
            },
            onPageFinished: (String url) {
              if (mounted) {
                setState(() {
                  _isLoading = false; // Sembunyikan loading
                });
              }
            },
          ),
        );

      // Remember target so we can retry from UI
      _lastTargetUrl = targetUrl;

      // Attempt to load; wrap in try/catch to avoid uncaught exceptions
      try {
        _webViewController.loadRequest(Uri.parse(targetUrl));
      } catch (e) {
        print('WebView loadRequest exception: $e');
        if (mounted) {
          setState(() {
            _isLoading = false;
            _loadErrorMessage = 'Gagal memulai WebView: $e';
            _isManualText =
                (widget.materi.detailMateri != null &&
                widget.materi.detailMateri!.isNotEmpty);
          });
        }
      }
    } else {
      // --- KONTEN TEKS MANUAL ---
      _isManualText = true;
      _isLoading = false; // Teks manual tidak perlu loading
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pelajarHeaderFooter,
      appBar: AppBar(
        title: Text(widget.materi.nama),
        backgroundColor: pelajarHeaderFooter,
        foregroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
        actions: [
          if (!_isManualText) // Hanya tampilkan jika ini file
            IconButton(
              icon: const Icon(Icons.open_in_browser),
              onPressed: () async {
                final url = _fullFileUrl ?? _lastTargetUrl;
                if (url == null) return;
                final uri = Uri.parse(url);
                try {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } catch (e) {
                  // Fallback: show snack
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal membuka URL: $e')),
                  );
                }
              },
            ),
        ],
      ),
      body: Container(decoration: backgroundGradient, child: _buildContent()),
    );
  }

  // Helper untuk menampilkan konten
  Widget _buildContent() {
    if (_isManualText) {
      // --- TAMPILAN UNTUK TEKS MANUAL ---
      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9), // Box putih transparan
          borderRadius: BorderRadius.circular(15),
        ),
        child: SingleChildScrollView(
          child: Text(
            widget.materi.detailMateri ?? 'Materi tidak tersedia.',
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 16,
              height: 1.5,
            ),
          ),
        ),
      );
    } else {
      // If loading failed, show an error with retry
      if (_loadErrorMessage != null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _loadErrorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    if (_lastTargetUrl != null) {
                      setState(() {
                        _isLoading = true;
                        _loadErrorMessage = null;
                      });
                      try {
                        _webViewController.loadRequest(
                          Uri.parse(_lastTargetUrl!),
                        );
                      } catch (e) {
                        setState(() {
                          _isLoading = false;
                          _loadErrorMessage = 'Retry failed: $e';
                        });
                      }
                    }
                  },
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        );
      }

      // --- TAMPILAN UNTUK PDF/PPT (WebView) ---
      return Stack(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: WebViewWidget(controller: _webViewController),
            ),
          ),
          if (_isLoading) const Center(child: CircularProgressIndicator()),
        ],
      );
    }
  }
}
