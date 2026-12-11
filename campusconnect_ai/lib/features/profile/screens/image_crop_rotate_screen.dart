import 'dart:convert' show base64Encode;
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';

class ImageCropRotateScreen extends StatefulWidget {
  final File? imageFile;
  final Uint8List? imageBytes;

  const ImageCropRotateScreen({
    super.key,
    this.imageFile,
    this.imageBytes,
  });

  @override
  State<ImageCropRotateScreen> createState() => _ImageCropRotateScreenState();
}

class _ImageCropRotateScreenState extends State<ImageCropRotateScreen> {
  final GlobalKey _cropKey = GlobalKey();
  final TransformationController _transformController = TransformationController();

  int _quarterTurns = 0;
  double _fineDegrees = 0.0;
  bool _flipHorizontal = false;
  bool _isProcessing = false;

  void _rotateClockwise() {
    setState(() {
      _quarterTurns = (_quarterTurns + 1) % 4;
    });
  }

  void _rotateCounterClockwise() {
    setState(() {
      _quarterTurns = (_quarterTurns - 1 + 4) % 4;
    });
  }

  void _toggleFlip() {
    setState(() {
      _flipHorizontal = !_flipHorizontal;
    });
  }

  void _resetAll() {
    setState(() {
      _quarterTurns = 0;
      _fineDegrees = 0.0;
      _flipHorizontal = false;
      _transformController.value = Matrix4.identity();
    });
  }

  Future<void> _applyCrop() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    try {
      final boundary =
          _cropKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        throw Exception('Render boundary is not available');
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 2.5);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw Exception('Failed to encode image byte data');
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();

      String resultPath;
      if (!kIsWeb) {
        final tempDir = await getTemporaryDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final file = File('${tempDir.path}/zyven_avatar_$timestamp.png');
        await file.writeAsBytes(pngBytes);
        resultPath = file.path;
      } else {
        resultPath = 'data:image/png;base64,${base64Encode(pngBytes)}';
      }

      if (mounted) {
        Navigator.pop(context, resultPath);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving cropped image: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalRadians = (_quarterTurns * math.pi / 2) + (_fineDegrees * math.pi / 180);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Text(
                    'Crop & Rotate',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  _isProcessing
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : TextButton(
                          onPressed: _applyCrop,
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Done',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                            ),
                          ),
                        ),
                ],
              ),
            ),

            // Instruction Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.pinch_rounded, color: Colors.white70, size: 16),
                  SizedBox(width: 6),
                  Text(
                    'Pinch to zoom & drag to reposition',
                    style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),

            // Crop Box Area
            Expanded(
              child: Center(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final boxSize = math.min(constraints.maxWidth * 0.88, constraints.maxHeight * 0.88);

                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // The Captured Boundary
                        RepaintBoundary(
                          key: _cropKey,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(boxSize * 0.45),
                            child: Container(
                              width: boxSize,
                              height: boxSize,
                              color: const Color(0xFF18181B),
                              child: InteractiveViewer(
                                transformationController: _transformController,
                                clipBehavior: Clip.none,
                                minScale: 0.6,
                                maxScale: 4.5,
                                child: Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()
                                    ..scale(_flipHorizontal ? -1.0 : 1.0, 1.0, 1.0)
                                    ..rotateZ(totalRadians),
                                  child: Center(
                                    child: widget.imageBytes != null
                                        ? Image.memory(widget.imageBytes!, fit: BoxFit.contain)
                                        : widget.imageFile != null
                                            ? Image.file(widget.imageFile!, fit: BoxFit.contain)
                                            : const SizedBox(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Clean White Guide Overlay (No orange tint or opacity haze)
                        IgnorePointer(
                          child: Container(
                            width: boxSize,
                            height: boxSize,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(boxSize * 0.45),
                              border: Border.all(
                                color: Colors.white,
                                width: 2.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  blurRadius: 16,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Grid Lines
                        IgnorePointer(
                          child: SizedBox(
                            width: boxSize,
                            height: boxSize,
                            child: CustomPaint(
                              painter: _CropGridPainter(
                                radius: boxSize * 0.45,
                                color: Colors.white.withValues(alpha: 0.25),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            // Bottom Control Panel
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              decoration: BoxDecoration(
                color: const Color(0xFF121214),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
                border: Border(
                  top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Fine Angle Adjustment Slider
                  Row(
                    children: [
                      const Icon(Icons.straighten_rounded, color: Colors.white60, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        '${_fineDegrees.toStringAsFixed(1)}°',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: Colors.white,
                            inactiveTrackColor: Colors.white12,
                            thumbColor: Colors.white,
                            trackHeight: 3,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                          ),
                          child: Slider(
                            value: _fineDegrees,
                            min: -45.0,
                            max: 45.0,
                            onChanged: (val) {
                              setState(() => _fineDegrees = val);
                            },
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _fineDegrees = 0),
                        child: const Text(
                          '0°',
                          style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Rotation and Flip Action Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildControlButton(
                        icon: Icons.rotate_90_degrees_ccw_rounded,
                        label: '-90°',
                        onTap: _rotateCounterClockwise,
                      ),
                      _buildControlButton(
                        icon: Icons.rotate_90_degrees_cw_rounded,
                        label: '+90°',
                        onTap: _rotateClockwise,
                      ),
                      _buildControlButton(
                        icon: Icons.flip_rounded,
                        label: 'Flip',
                        isActive: _flipHorizontal,
                        onTap: _toggleFlip,
                      ),
                      _buildControlButton(
                        icon: Icons.refresh_rounded,
                        label: 'Reset',
                        onTap: _resetAll,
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

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? Colors.white.withValues(alpha: 0.22) : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.08),
            width: 1.2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CropGridPainter extends CustomPainter {
  final double radius;
  final Color color;

  _CropGridPainter({required this.radius, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final w = size.width;
    final h = size.height;

    // Rule of thirds lines
    canvas.drawLine(Offset(w / 3, 0), Offset(w / 3, h), paint);
    canvas.drawLine(Offset(2 * w / 3, 0), Offset(2 * w / 3, h), paint);
    canvas.drawLine(Offset(0, h / 3), Offset(w, h / 3), paint);
    canvas.drawLine(Offset(0, 2 * h / 3), Offset(w, 2 * h / 3), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
