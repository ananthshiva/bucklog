import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

enum CameraFailure { denied, unavailable }

class CameraSessionException implements Exception {
  const CameraSessionException(this.failure, [this.detail]);
  final CameraFailure failure;
  final String? detail;
}

/// The live camera behind the payment screen's photo panel. Behind an
/// interface so tests and previews can supply a fake.
abstract class CameraSession {
  /// Throws [CameraSessionException].
  Future<void> start();
  Widget buildPreview();

  /// Aspect ratio of the preview (width / height, portrait).
  double get aspectRatio;

  /// Takes a photo and returns the path of a temporary JPEG.
  Future<String> takePicture();
  Future<void> dispose();
}

class DeviceCameraSession implements CameraSession {
  CameraController? _controller;

  @override
  Future<void> start() async {
    if (_controller?.value.isInitialized ?? false) return;
    final List<CameraDescription> cameras;
    try {
      cameras = await availableCameras();
    } on CameraException catch (e) {
      throw CameraSessionException(CameraFailure.unavailable, e.description);
    }
    if (cameras.isEmpty) {
      throw const CameraSessionException(CameraFailure.unavailable);
    }
    final back = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );
    final controller = CameraController(
      back,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    try {
      await controller.initialize();
      await controller.setFlashMode(FlashMode.off);
    } on CameraException catch (e) {
      await controller.dispose();
      final denied = e.code.contains('Denied') || e.code.contains('denied');
      throw CameraSessionException(
        denied ? CameraFailure.denied : CameraFailure.unavailable,
        e.description,
      );
    }
    _controller = controller;
  }

  @override
  double get aspectRatio {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return 3 / 4;
    // previewSize is landscape; the panel is portrait.
    return 1 / c.value.aspectRatio;
  }

  @override
  Widget buildPreview() {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return const SizedBox.shrink();
    return CameraPreview(c);
  }

  @override
  Future<String> takePicture() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) {
      throw const CameraSessionException(CameraFailure.unavailable);
    }
    final file = await c.takePicture();
    return file.path;
  }

  @override
  Future<void> dispose() async {
    final c = _controller;
    _controller = null;
    await c?.dispose();
  }
}
