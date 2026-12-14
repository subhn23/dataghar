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
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionTimeoutMs: 150,
    autoZoom: true,
  );
  bool _found = false;
  double _zoom = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Paste code'),
          ),
        ],
      ),
      body: Stack(
        children: [
          LayoutBuilder(
            builder: (context, box) => GestureDetector(
              onTapDown: kIsWeb
                  ? null
                  : (details) {
                      final local = details.localPosition;
                      _controller.setFocusPoint(
                        Offset(
                          (local.dx / box.maxWidth).clamp(0.0, 1.0),
                          (local.dy / box.maxHeight).clamp(0.0, 1.0),
                        ),
                      );
                    },
              child: MobileScanner(
                controller: _controller,
                onDetect: (capture) {
                  for (final barcode in capture.barcodes) {
                    final value = barcode.rawValue;
                    if (_found ||
                        value == null ||
                        (!value.startsWith('DG1:') &&
                            !value.startsWith('DG2:'))) {
                      continue;
                    }
                    _found = true;
                    Navigator.pop(context, value);
                  }
                },
              ),
            ),
          ),
          Center(
            child: IgnorePointer(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.primary, width: 3),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Card(
              color: scheme.surface.withValues(alpha: 0.9),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      kIsWeb
                          ? 'Hold the QR ~30 cm away so your webcam stays sharp, '
                                'or zoom in below.'
                          : 'Point at the QR code (tap screen to focus).',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                    Row(
                      children: [
                        const Icon(Icons.zoom_out, size: 18),
                        Expanded(
                          child: Slider(
                            value: _zoom,
                            onChanged: (v) {
                              setState(() => _zoom = v);
                              _controller.setZoomScale(v);
                            },
                          ),
                        ),
                        const Icon(Icons.zoom_in, size: 18),
                      ],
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
