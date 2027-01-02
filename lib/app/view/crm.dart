import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/session.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/shared_pref.dart';
import 'package:ultimate_salon_owner_flutter/app/util/constants.dart';
import 'package:ultimate_salon_owner_flutter/app/util/theme.dart';
import 'package:ultimate_salon_owner_flutter/app/util/toast.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

/// Opens the shop's CRM without a second login.
///
/// Each time the screen opens it swaps the partner login token for a fresh
/// CRM token. The CRM token is kept only in the web view address: it is not
/// saved and not written to the log.
class CrmScreen extends StatefulWidget {
  const CrmScreen({super.key});

  static bool get isAvailable => AppConstants.crmWebUrl.isNotEmpty;

  @override
  State<CrmScreen> createState() => _CrmScreenState();
}

class _CrmScreenState extends State<CrmScreen> {
  WebViewController? _web;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final prefs = Get.find<SharedPreferencesManager>();
    final response = await Get.find<ApiService>().postPrivate(
      AppConstants.crmPartnerAuth,
      <String, dynamic>{},
      prefs.getString('token') ?? '',
    );
    if (!mounted) return;

    if (response.statusCode == 401) {
      // The session handler asks the partner to log in again.
      if (!SessionManager.isExpiring) showToast('Please login again'.tr);
      Get.back();
      return;
    }
    final token = ApiService.parseMap(response.jsonMap['data'])['token']
            ?.toString() ??
        '';
    if (!response.isSuccess || token.isEmpty) {
      setState(() {
        _loading = false;
        _error = ApiService.errorMessage(response).tr;
      });
      return;
    }

    final base = AppConstants.crmWebUrl.replaceAll(RegExp(r'/+$'), '');
    final url = Uri.parse(
        '$base/#/partner?token=${Uri.encodeQueryComponent(token)}');

    if (kIsWeb) {
      // No web view in a browser: open the CRM in a new tab.
      await launchUrl(url, webOnlyWindowName: '_blank');
      if (mounted) Get.back();
      return;
    }

    final web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (request) {
          final target = Uri.tryParse(request.url);
          if (target != null && _opensOutside(target)) {
            launchUrl(target, mode: LaunchMode.externalApplication);
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
        onPageFinished: (_) {
          if (mounted && _loading) setState(() => _loading = false);
        },
        onWebResourceError: (error) {
          if (error.isForMainFrame == true && mounted) {
            setState(() {
              _loading = false;
              _error = 'Could not open the CRM. Check your internet.'.tr;
            });
          }
        },
      ));

    final platform = web.platform;
    if (platform is AndroidWebViewController) {
      // Android shows no file chooser unless the app gives one.
      await platform.setOnShowFileSelector(_pickFiles);
    }

    await web.loadRequest(url);
    if (mounted) setState(() => _web = web);
  }

  /// WhatsApp and printing do not work inside a web view.
  bool _opensOutside(Uri uri) {
    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') return true; // tel:, whatsapp:
    final host = uri.host.toLowerCase();
    if (host == 'wa.me' || host.endsWith('whatsapp.com')) return true;
    return uri.path.contains('/print') || uri.fragment.contains('/print');
  }

  Future<List<String>> _pickFiles(FileSelectorParams params) async {
    final picker = ImagePicker();
    try {
      if (params.mode == FileSelectorMode.openMultiple) {
        final files = await picker.pickMultiImage(imageQuality: 85);
        return files.map((f) => Uri.file(f.path).toString()).toList();
      }
      final file =
          await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      return file == null ? <String>[] : [Uri.file(file.path).toString()];
    } catch (_) {
      return <String>[];
    }
  }

  Future<bool> _goBackInWeb() async {
    final web = _web;
    if (web != null && await web.canGoBack()) {
      await web.goBack();
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _goBackInWeb()) Get.back();
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: ThemeProvider.appColor,
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(
            'CRM'.tr,
            style: const TextStyle(fontFamily: 'bold', color: Colors.white),
          ),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Get.back(),
          ),
        ),
        body: Stack(
          children: [
            if (_web != null && _error == null)
              WebViewWidget(controller: _web!),
            if (_error != null) _buildError(),
            if (_loading && _error == null) _buildLoader(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoader() {
    return Container(
      color: Colors.white,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: ThemeProvider.appColor),
          const SizedBox(height: 16),
          Text(
            'Opening your shop…'.tr,
            style: const TextStyle(fontFamily: 'medium', fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'medium', fontSize: 15),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: ThemeProvider.appColor),
              onPressed: _open,
              child: Text('Try again'.tr,
                  style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
