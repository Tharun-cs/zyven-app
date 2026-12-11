import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../../../core/constants/app_colors.dart';

class CropProfilePhotoDialog extends StatefulWidget {
  final Uint8List imageBytes;

  const CropProfilePhotoDialog({
    super.key,
    required this.imageBytes,
  });

  static Future<Uint8List?> show(BuildContext context, Uint8List imageBytes) {
    return showDialog<Uint8List>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CropProfilePhotoDialog(imageBytes: imageBytes),
    );
  }

  @override
  State<CropProfilePhotoDialog> createState() => _CropProfilePhotoDialogState();
}

class _CropProfilePhotoDialogState extends State<CropProfilePhotoDialog> {
  final GlobalKey _cropKey = GlobalKey();
  double _scale = 1.0;
  Offset _offset = Offset.zero;
  int _quarterTurns = 0;
  bool _isProcessing = false;

  void _rotateClockwise() {
    setState(() {
      _quarterTurns = (_quarterTurns + 1) % 4;
    });
  }

  void _resetCrop() {
    setState(() {
      _scale = 1.0;
      _offset = Offset.zero;
      _quarterTurns = 0;
    });
  }

  void _nudge(double dx, double dy) {
    setState(() {
      _offset += Offset(dx, dy);
    });
  }

  Future<void> _captureCrop() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    try {
      await Future.delayed(const Duration(milliseconds: 60));
      final boundary =
          _cropKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        if (mounted) Navigator.of(context).pop(null);
        return;
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 2.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData != null && mounted) {
        final croppedBytes = byteData.buffer.asUint8List();
        Navigator.of(context).pop(croppedBytes);
      } else if (mounted) {
        Navigator.of(context).pop(null);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to crop image: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;
    final cropBoxSize = (size.width * 0.65).clamp(210.0, 280.0);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 430),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.border,
            width: 1.2,
          ),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.darkSurfaceMuted : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(Icons.crop_rounded,
                                  color: isDark ? AppColors.darkTextPrimary : const Color(0xFF1E293B), size: 18),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Crop Profile Photo',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.textPrimary,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Drag image to position • Use slider to zoom & crop',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                    onPressed: _isProcessing
                        ? null
                        : () => Navigator.of(context).pop(null),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Interactive Crop Viewport with Gesture Detector
              Center(
                child: GestureDetector(
                  onScaleUpdate: (details) {
                    setState(() {
                      _offset += details.focalPointDelta;
                      if (details.scale != 1.0) {
                        _scale = (_scale * details.scale).clamp(1.0, 3.5);
                      }
                    });
                  },
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Square background frame
                      Container(
                        width: cropBoxSize,
                        height: cropBoxSize,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(cropBoxSize / 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: RepaintBoundary(
                            key: _cropKey,
                            child: Container(
                              width: cropBoxSize,
                              height: cropBoxSize,
                              color: Colors.black,
                              child: ClipRect(
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Transform.translate(
                                      offset: _offset,
                                      child: Transform.scale(
                                        scale: _scale,
                                        child: RotatedBox(
                                          quarterTurns: _quarterTurns,
                                          child: Image.memory(
                                            widget.imageBytes,
                                            fit: BoxFit.cover,
                                            width: cropBoxSize,
                                            height: cropBoxSize,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Overlay Rule-of-Thirds Grid & Boundary
                      IgnorePointer(
                        child: Container(
                          width: cropBoxSize,
                          height: cropBoxSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2.2,
                            ),
                          ),
                          child: ClipOval(
                            child: CustomPaint(
                              painter: _CropGridPainter(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Zoom Slider & Percentage
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceMuted
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(Icons.zoom_out_rounded,
                        size: 18, color: isDark ? AppColors.darkTextPrimary : const Color(0xFF1E293B)),
                    Expanded(
                      child: Slider(
                        value: _scale,
                        min: 1.0,
                        max: 3.5,
                        activeColor: isDark ? Colors.white : const Color(0xFF1E293B),
                        inactiveColor: isDark
                            ? Colors.white24
                            : Colors.black12,
                        onChanged: (val) {
                          setState(() => _scale = val);
                        },
                      ),
                    ),
                    Icon(Icons.zoom_in_rounded,
                        size: 18, color: isDark ? AppColors.darkTextPrimary : const Color(0xFF1E293B)),
                    const SizedBox(width: 6),
                    Text(
                      '${(_scale * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: isDark ? AppColors.darkTextPrimary : const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Tool Actions: Direction Nudge, Rotate 90, Reset
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  // 4-Way Directional Nudge buttons
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildNudgeButton(Icons.arrow_back_rounded, () => _nudge(-20, 0), isDark),
                      const SizedBox(width: 4),
                      _buildNudgeButton(Icons.arrow_upward_rounded, () => _nudge(0, -20), isDark),
                      const SizedBox(width: 4),
                      _buildNudgeButton(Icons.arrow_downward_rounded, () => _nudge(0, 20), isDark),
                      const SizedBox(width: 4),
                      _buildNudgeButton(Icons.arrow_forward_rounded, () => _nudge(20, 0), isDark),
                    ],
                  ),

                  // Rotate & Reset
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildToolButton(
                        icon: Icons.rotate_right_rounded,
                        label: 'Rotate 90°',
                        onTap: _rotateClockwise,
                        isDark: isDark,
                      ),
                      const SizedBox(width: 8),
                      _buildToolButton(
                        icon: Icons.refresh_rounded,
                        label: 'Reset',
                        onTap: _resetCrop,
                        isDark: isDark,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Bottom Confirmation Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(
                          color: isDark ? AppColors.darkBorder : AppColors.border,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _isProcessing
                          ? null
                          : () => Navigator.of(context).pop(null),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _isProcessing ? null : _captureCrop,
                      icon: _isProcessing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Icon(Icons.check_rounded, color: Colors.white, size: 18),
                      label: Text(
                        _isProcessing ? 'Cropping...' : 'Crop & Set Profile',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNudgeButton(IconData icon, VoidCallback onTap, bool isDark) {
    return InkWell(
      onTap: _isProcessing ? null : onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurfaceMuted : Colors.grey.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.border,
          ),
        ),
        child: Icon(icon, size: 15, color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
      ),
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return InkWell(
      onTap: _isProcessing ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurfaceMuted : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : const Color(0xFFCBD5E1),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: isDark ? AppColors.darkTextPrimary : const Color(0xFF1E293B)),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkTextPrimary : const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CropGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final oneThirdH = size.height / 3;
    canvas.drawLine(Offset(0, oneThirdH), Offset(size.width, oneThirdH), paint);
    canvas.drawLine(Offset(0, oneThirdH * 2), Offset(size.width, oneThirdH * 2), paint);

    final oneThirdW = size.width / 3;
    canvas.drawLine(Offset(oneThirdW, 0), Offset(oneThirdW, size.height), paint);
    canvas.drawLine(Offset(oneThirdW * 2, 0), Offset(oneThirdW * 2, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
