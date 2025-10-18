import 'package:flutter/material.dart';

/// A reusable site header widget with a logo and navigation buttons.
class SiteHeader extends StatelessWidget {
  final bool showBack;
  final VoidCallback? onBack;
  final String? logoAsset;        // NEW
  final String title;             // NEW
  final IconData? menuIcon;
  final VoidCallback? onMenuPressed;
  final ValueChanged<dynamic>? onMenuSelect;
  final List<PopupMenuEntry<dynamic>>? menuItems;

  const SiteHeader({
    Key? key,
    this.showBack = false,
    this.onBack,
    this.logoAsset,
    this.title = 'PBX Exchange',
    this.menuIcon,
    this.onMenuPressed,
    this.onMenuSelect,
    this.menuItems,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Site header',
      container: true,
      child: Material(
        elevation: 2,
        color: colorScheme.surface,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              if (showBack)
                IconButton(
                  tooltip: 'Back',
                  icon: Icon(Icons.arrow_back, color: colorScheme.onSurface, size: 18),
                  onPressed: onBack ?? () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
              if (logoAsset != null)
                Image.asset(
                  logoAsset!,
                  height: 52, // increased from 36 for better visibility
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high, // improves clarity
                  errorBuilder: (context, _, __) =>
                      Icon(Icons.local_pharmacy, size: 36, color: colorScheme.onSurface.withOpacity(0.6)),
                )
              else
                const FlutterLogo(size: 52),
              const Spacer(),
              PopupMenuButton<dynamic>(
                tooltip: 'Menu',
                icon: Icon(Icons.menu, color: colorScheme.onSurface),
                onSelected: onMenuSelect ?? (_) {},
                itemBuilder: (context) => menuItems ?? [],
              ),
            ],
          ),
        ),
      ),
    );
  }
}