import 'package:flutter/material.dart';

/// Centers a phone-sized play area and scales it to fit any window.
///
/// Fixes Sizer (`.w` / `.h` / `.sp`) blowing up on wide desktop / YouTube
/// Playables viewports, and satisfies Playables letterbox/pillarbox rules.
class AppViewport extends StatelessWidget {
  const AppViewport({super.key, required this.child});

  /// Design canvas matching a typical phone layout the UI was built for.
  static const Size designSize = Size(390, 844);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final outer = MediaQuery.of(context);

    return ColoredBox(
      color: const Color(0xFF05050A),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxW = constraints.maxWidth;
          final maxH = constraints.maxHeight;

          // Scale design canvas to fit (contain) — letterbox / pillarbox as needed.
          final scale = (maxW / designSize.width < maxH / designSize.height)
              ? maxW / designSize.width
              : maxH / designSize.height;

          final playW = designSize.width * scale;
          final playH = designSize.height * scale;

          return Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: SizedBox(
                  width: playW,
                  height: playH,
                  child: FittedBox(
                    fit: BoxFit.fill,
                    child: SizedBox(
                      width: designSize.width,
                      height: designSize.height,
                      child: MediaQuery(
                        data: outer.copyWith(
                          size: designSize,
                          // Keep safe areas proportional so notches don't dominate web.
                          padding: EdgeInsets.only(
                            top: outer.padding.top.clamp(0, 24),
                            bottom: outer.padding.bottom.clamp(0, 24),
                            left: 0,
                            right: 0,
                          ),
                          viewPadding: EdgeInsets.only(
                            top: outer.viewPadding.top.clamp(0, 24),
                            bottom: outer.viewPadding.bottom.clamp(0, 24),
                          ),
                          viewInsets: EdgeInsets.zero,
                        ),
                        child: ClipRect(child: child),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
