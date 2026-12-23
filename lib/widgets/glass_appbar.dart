import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:kissan_connect_expert/constants/app_colors.dart';

class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final Widget? leading;
  final List<Widget>? actions;
  final double height;
  final bool centerTitle;
  final double blurSigma;

  const GlassAppBar({
    super.key,
    required this.title,
    this.leading,
    this.actions,
    this.height = kToolbarHeight,
    this.centerTitle = false,
    this.blurSigma = 18.0,
  });

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          height: height + topPadding,
          padding: EdgeInsets.only(top: topPadding),
          decoration: BoxDecoration(
            color: AppColors.glassFill,
            border: const Border(
              bottom: BorderSide(color: AppColors.glassBorder, width: 1),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: NavigationToolbar(
            leading:
                leading ??
                (Navigator.canPop(context)
                    ? IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 20,
                          color: AppColors.textPrimary,
                        ),
                        onPressed: () => Navigator.pop(context),
                      )
                    : null),
            middle: DefaultTextStyle(
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
              child: title,
            ),
            trailing: actions != null
                ? Row(mainAxisSize: MainAxisSize.min, children: actions!)
                : null,
            centerMiddle: centerTitle,
            middleSpacing: 12,
          ),
        ),
      ),
    );
  }
}
