import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// There is no camera scanner for Linux; codes are pasted there.
bool get canScan => kIsWeb || defaultTargetPlatform == TargetPlatform.android;

/// Call once at startup. Keeps the web scanner from fetching its library from
/// a public server: `web/zxing.min.js` is served with the app.
void configureScanner() {
  if (!kIsWeb) return;
  MobileScannerPlatform.instance
    ..setWebBarcodeReader(WebBarcodeReader.zxingJs)
    ..setBarcodeLibraryScriptUrl('zxing.min.js');
}

/// Returns the first DataGhar code the camera sees.
class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  bool _found = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Scan code')),
    body: MobileScanner(
      onDetect: (capture) {
        for (final barcode in capture.barcodes) {
          final value = barcode.rawValue;
          if (_found || value == null || !value.startsWith('DG1:')) continue;
          _found = true;
          Navigator.pop(context, value);
        }
      },
    ),
  );
}
