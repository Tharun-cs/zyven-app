import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class CCAvatar extends StatelessWidget {
  final double size;
  final String? name;
  final VoidCallback? onTap;

  const CCAvatar({
    super.key,
    this.size = 40,
    this.name = 'Alex Johnson',
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [AppColors.primaryLight, AppColors.primary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            (name != null && name!.isNotEmpty)
                ? name!.substring(0, 1).toUpperCase()
                : 'A',
            style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.45,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
