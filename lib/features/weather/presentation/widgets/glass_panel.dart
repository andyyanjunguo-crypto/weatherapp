import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

/// A frosted-glass card: blurs the sky behind it, with a faint sheen and a
/// hairline border. Takes the place of a [Card] on the weather background.
class GlassPanel extends StatelessWidget {
  const GlassPanel({super.key, required this.child});

  final Widget child;

  static const _radius = BorderRadius.all(Radius.circular(24));

  @override
  Widget build(BuildContext context) {
    // The same margin as a Card, so layouts that relied on it still line up.
    return Padding(
      padding: const EdgeInsets.all(4),
      child: ClipRRect(
        borderRadius: _radius,
        // Grouped: panels in one BackdropGroup share a single backdrop read.
        child: BackdropFilter.grouped(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: DecoratedBox(
            // Smoked first, so light text stays readable over bright clouds.
            decoration: const BoxDecoration(color: Color(0x2E000000)),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: _radius,
                border: Border.all(color: const Color(0x2EFFFFFF)),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0x2BFFFFFF), Color(0x0AFFFFFF)],
                ),
              ),
              // For ink splashes, which need a Material ancestor.
              child: Material(type: MaterialType.transparency, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
