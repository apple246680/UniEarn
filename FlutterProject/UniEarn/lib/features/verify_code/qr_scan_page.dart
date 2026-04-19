import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';

/// Scan a `uniearn://verify/{taskId}/{code}` QR.
/// Pops with a `(taskId, code)` record on success, or `null` on cancel.
class QrScanResult {
  final String taskId;
  final String code;
  const QrScanResult(this.taskId, this.code);
}

class QrScanPage extends StatefulWidget {
  /// Expected task id (so a stray QR from another task is rejected).
  final String expectedTaskId;
  const QrScanPage({super.key, required this.expectedTaskId});

  @override
  State<QrScanPage> createState() => _QrScanPageState();
}

class _QrScanPageState extends State<QrScanPage> {
  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _handled = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;
      const prefix = 'uniearn://verify/';
      if (!raw.startsWith(prefix)) {
        setState(() => _error = '非 UniEarn 的 QR');
        continue;
      }
      final parts = raw.substring(prefix.length).split('/');
      if (parts.length != 2 || parts[1].length != 4) {
        setState(() => _error = 'QR 格式錯誤');
        continue;
      }
      final scannedTaskId = parts[0];
      final scannedCode = parts[1];
      if (scannedTaskId != widget.expectedTaskId) {
        setState(() => _error = '不是本筆任務的 QR');
        continue;
      }
      _handled = true;
      Navigator.of(context).pop(QrScanResult(scannedTaskId, scannedCode));
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(controller: _controller, onDetect: _onDetect),
          // scan frame
          Center(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.accent500, width: 3),
                borderRadius: Rad.br24,
              ),
            ),
          ),
          // top bar
          SafeArea(
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => context.pop(),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.flash_on, color: Colors.white),
                  onPressed: () => _controller.toggleTorch(),
                ),
                IconButton(
                  icon:
                      const Icon(Icons.flip_camera_ios, color: Colors.white),
                  onPressed: () => _controller.switchCamera(),
                ),
              ],
            ),
          ),
          // bottom hint
          Positioned(
            left: 0,
            right: 0,
            bottom: 40,
            child: Column(
              children: [
                const Text(
                  '請將發單者出示的 QR 對準方框',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: Sp.s2),
                if (_error != null)
                  Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: Sp.s6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: Sp.s3,
                      vertical: Sp.s2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.85),
                      borderRadius: Rad.br12,
                    ),
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
