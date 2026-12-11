import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../theme/app_typography.dart';

enum CCButtonVariant { primary, sunset, secondary, outline, text }

class CCButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final CCButtonVariant variant;
  final Widget? icon;
  final bool isLoading;
  final double? width;
  final double height;
  final double borderRadius;
  final bool showArrowBadge;

  const CCButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = CCButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.width,
    this.height = 54,
    this.borderRadius = 32,
    this.showArrowBadge = true,
  });

  @override
  Widget build(BuildContext context) {
    if (variant == CCButtonVariant.primary || variant == CCButtonVariant.sunset) {
      final gradient = variant == CCButtonVariant.sunset
          ? AppColors.sunsetGradient
          : AppColors.ctaGradient;

      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: onPressed == null ? null : gradient,
          color: onPressed == null ? AppColors.textMuted.withValues(alpha: 0.3) : null,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: onPressed == null
              ? null
              : [
                  BoxShadow(
                    color: (variant == CCButtonVariant.sunset
                            ? AppColors.coral
                            : AppColors.primary)
                        .withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isLoading ? null : onPressed,
            borderRadius: BorderRadius.circular(borderRadius),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Center(
                child: isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Row(
                        mainAxisSize: width != null ? MainAxisSize.max : MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (showArrowBadge && width != null)
                            const SizedBox(width: 32),
                          Flexible(
                            fit: width != null ? FlexFit.tight : FlexFit.loose,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                text,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.button(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ),
                          if (showArrowBadge)
                            Container(
                              width: 32,
                              height: 32,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.arrow_forward_rounded,
                                size: 17,
                                color: variant == CCButtonVariant.sunset
                                    ? AppColors.coral
                                    : AppColors.primary,
                              ),
                            )
                          else if (width != null)
                            const SizedBox(width: 32),
                        ],
                      ),
              ),
            ),
          ),
        ),
      );
    }

    if (variant == CCButtonVariant.outline) {
      return SizedBox(
        width: width,
        height: height,
        child: OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            side: const BorderSide(color: AppColors.border, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            elevation: 0,
          ),
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                )
              : Text(
                  text,
                  style: AppTypography.button(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      );
    }

    if (variant == CCButtonVariant.secondary) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.pastelPurpleBg,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isLoading ? null : onPressed,
            borderRadius: BorderRadius.circular(borderRadius),
            child: Center(
              child: Text(
                text,
                style: AppTypography.button(
                  color: AppColors.primary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return TextButton(
      onPressed: isLoading ? null : onPressed,
      child: Text(
        text,
        style: AppTypography.button(
          color: AppColors.primary,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
