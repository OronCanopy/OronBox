import 'package:oronbox/src/app/widgets/app_state_view.dart';
import 'package:file_picker/file_picker.dart' show FileType;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, compute;
import 'package:image/image.dart' as image;
import 'package:flutter_zxing/scanner.dart' as zxing;
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/utils/picked_file.dart';
import 'package:oronbox/src/app/widgets/app_scaffold_messenger.dart';
import 'package:oronbox/src/app/widgets/page_container.dart';
import 'package:oronbox/src/app/widgets/sys_app_bar.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';

Future<String?> showQrScannerPage(BuildContext context, {String? title}) {
  return Navigator.of(context).push<String>(
    MaterialPageRoute(builder: (_) => QrScannerPage(title: title)),
  );
}

class QrScannerPage extends StatefulWidget {
  const QrScannerPage({this.title, super.key});

  final String? title;

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage> {
  bool _completed = false;
  bool _pickingImage = false;
  bool _cameraFailed = false;
  int _cameraGeneration = 0;
  zxing.ScannerController? _controller;

  zxing.ScannerController _ensureController() {
    return _controller ??= zxing.ScannerController(
      formats: const {zxing.BarcodeFormat.qrCode},
      options: const zxing.ReaderOptions(tryInvert: true),
      scanWindow: const zxing.ScanWindow.full(),
      repeatAfter: const Duration(milliseconds: 200),
    );
  }

  void _resetController() {
    _controller?.dispose();
    _controller = null;
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  bool get _supportsCamera =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  void _finish(String? text) {
    if (_completed || !mounted || text == null || text.trim().isEmpty) return;
    _completed = true;
    Navigator.of(context).pop(text.trim());
  }

  void _cameraError() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_completed && !_pickingImage) {
        setState(() => _cameraFailed = true);
      }
    });
  }

  Future<void> _pickImage() async {
    if (_pickingImage || _completed) return;
    setState(() => _pickingImage = true);
    final l10n = AppLocalizations.of(context)!;
    try {
      // Unmount the camera before opening the picker or a result dialog.
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      final selected = await pickFileData(
        type: FileType.image,
        loadBytes: true,
        maxBytes: 20 * 1024 * 1024,
      );
      if (!mounted || selected == null) return;
      final result = await compute(_decodeQrImage, selected);
      if (!mounted || _completed) return;
      if (result.failed) {
        _showMessage(l10n.qrScanImageFailed);
        return;
      }
      final values = result.values;
      if (values.isEmpty) {
        _showMessage(l10n.qrScanNoCode);
      } else if (values.length == 1) {
        _finish(values.single);
      } else {
        final selected = await showDialog<String>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.qrScanChooseCode),
            content: SizedBox(
              width: 420,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: values.length,
                itemBuilder: (_, index) => ListTile(
                  leading: const Icon(Icons.qr_code),
                  title: Text(l10n.qrScanCodeLabel(index + 1)),
                  onTap: () => Navigator.of(dialogContext).pop(values[index]),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l10n.cancel),
              ),
            ],
          ),
        );
        _finish(selected);
      }
    } catch (_) {
      if (mounted && !_completed) _showMessage(l10n.qrScanImageFailed);
    } finally {
      if (mounted && !_completed) setState(() => _pickingImage = false);
    }
  }

  void _showMessage(String text) {
    appScaffoldMessengerOf(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: SysAppBar(
        secondary: true,
        title: Text(widget.title ?? l10n.scanQrCode),
      ),
      body: PageContainer(
        maxWidth: 560,
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = constraints.maxWidth < constraints.maxHeight
                      ? constraints.maxWidth
                      : constraints.maxHeight;
                  return Center(
                    child: SizedBox.square(
                      dimension: size,
                      child: Card.outlined(
                        color: colors.surfaceContainerLow,
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            cardRadiusFor(context),
                          ),
                          side: BorderSide(color: colors.primary, width: 2),
                        ),
                        child: _pickingImage
                            ? const Center(child: CircularProgressIndicator())
                            : !_supportsCamera
                            ? EmptyStateView(
                                compact: true,
                                icon: Icons.qr_code_scanner,
                                title: kIsWeb
                                    ? l10n.qrScanUnsupported
                                    : l10n.qrScanCameraUnavailable,
                                message: kIsWeb
                                    ? null
                                    : l10n.qrScanCameraUnavailableMessage,
                              )
                            : _cameraFailed
                            ? ErrorStateView(
                                compact: true,
                                icon: Icons.qr_code_scanner,
                                title: l10n.qrScanCameraUnavailable,
                                message: l10n.qrScanCameraUnavailableMessage,
                                retryLabel: l10n.retry,
                                onRetry: () => setState(() {
                                  _cameraFailed = false;
                                  _resetController();
                                  _cameraGeneration++;
                                }),
                              )
                            : zxing.BarcodeScanner(
                                key: ValueKey(_cameraGeneration),
                                controller: _ensureController(),
                                placeholderBuilder: (_) => const Center(
                                  child: CircularProgressIndicator(),
                                ),
                                errorBuilder: (_, _) {
                                  _cameraError();
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                },
                                onDetect: (capture) {
                                  if (!_pickingImage &&
                                      capture.barcodes.isNotEmpty) {
                                    _finish(capture.barcodes.first.text);
                                  }
                                },
                              ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: FilledButton.tonal(
                  onPressed: _pickingImage || kIsWeb ? null : _pickImage,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.image_outlined),
                      const SizedBox(width: 8),
                      Text(l10n.qrScanFromImage),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<({List<String> values, bool failed})> _decodeQrImage(
  PickedFileData selected,
) async {
  final file = selected.xFile;
  if (file == null || await file.length() > 20 * 1024 * 1024) {
    return (values: <String>[], failed: true);
  }
  final bytes = await file.readAsBytes();
  final decoder = image.findDecoderForData(bytes);
  final info = decoder?.startDecode(bytes);
  if (info == null ||
      info.width <= 0 ||
      info.height <= 0 ||
      info.width * info.height > 32000000) {
    return (values: <String>[], failed: true);
  }
  const reader = zxing.BarcodeReader(
    formats: {zxing.BarcodeFormat.qrCode},
    options: zxing.ReaderOptions(
      tryHarder: true,
      tryRotate: true,
      tryInvert: true,
      tryDownscale: true,
    ),
  );
  final codes = await reader.readAll(bytes, maxBarcodes: 16);
  return (
    values: codes
        .map((code) => code.text.trim())
        .where((text) => text.isNotEmpty)
        .toSet()
        .toList(),
    failed: false,
  );
}
