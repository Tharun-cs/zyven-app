import 'dart:convert' show base64Decode;
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

class CCBuddyAvatar extends StatelessWidget {
  final double size;
  final String? imageUrl;
  final bool isCircular;

  const CCBuddyAvatar({
    super.key,
    this.size = 56,
    this.imageUrl,
    this.isCircular = false,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.trim().isNotEmpty) {
      final url = imageUrl!.trim();
      Widget imageWidget;

      if (url.startsWith('data:image')) {
        try {
          final commaIdx = url.indexOf(',');
          final base64Data = commaIdx != -1 ? url.substring(commaIdx + 1) : url;
          final bytes = base64Decode(base64Data);
          imageWidget = Image.memory(
            bytes,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _buildBuddyFace(),
          );
        } catch (_) {
          imageWidget = _buildBuddyFace();
        }
      } else if (kIsWeb ||
          url.startsWith('http://') ||
          url.startsWith('https://') ||
          url.startsWith('blob:')) {
        imageWidget = Image.network(
          url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildBuddyFace(),
        );
      } else {
        imageWidget = Image.file(
          File(url),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildBuddyFace(),
        );
      }

      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: isCircular ? null : BorderRadius.circular(size * 0.45),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: isCircular
            ? ClipOval(child: imageWidget)
            : ClipRRect(
                borderRadius: BorderRadius.circular(size * 0.45),
                child: imageWidget,
              ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircular ? null : BorderRadius.circular(size * 0.45),
        gradient: const RadialGradient(
          center: Alignment(-0.3, -0.4),
          radius: 0.9,
          colors: [
            Color(0xFFFFD1DC),
            Color(0xFFE2D4FF),
            Color(0xFFC3B0FE),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFC3B0FE).withValues(alpha: 0.5),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
          const BoxShadow(
            color: Colors.white,
            blurRadius: 6,
            offset: Offset(-3, -3),
          ),
        ],
      ),
      child: Center(
        child: _buildBuddyFace(),
      ),
    );
  }

  Widget _buildBuddyFace() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Eyes with cute blush
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 5,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFF332066),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 5,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFF332066),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        // Smiling mouth
        Container(
          width: 8,
          height: 4,
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Color(0xFF332066), width: 1.6),
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(5),
              bottomRight: Radius.circular(5),
            ),
          ),
        ),
      ],
    );
  }
}
