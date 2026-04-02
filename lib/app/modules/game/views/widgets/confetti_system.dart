import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

class Particle {
  Offset position;
  Offset velocity;
  double rotation;
  double rotationSpeed;
  int spriteIndex;

  Particle({
    required this.position,
    required this.velocity,
    required this.rotation,
    required this.rotationSpeed,
    required this.spriteIndex,
  });
}

class ConfettiController {
  List<Particle> particles = [];
  bool isPlaying = false;
  final Random _rnd = Random();

  void play(Size screenSize) {
    isPlaying = true;
    particles.clear();
    
    // Initialize 100-150 particles
    final count = 100 + _rnd.nextInt(51);
    
    // Starting position from the center of the dashboard space
    final startX = screenSize.width / 2;
    final startY = screenSize.height / 2 + 50;

    for (int i = 0; i < count; i++) {
        // Random upward and outward burst (dx between -5 and 5, dy between -10 and -20).
      particles.add(
        Particle(
          position: Offset(startX, startY),
          velocity: Offset(
            -5 + _rnd.nextDouble() * 10,
            -10 - _rnd.nextDouble() * 10,
          ),
          rotation: _rnd.nextDouble() * 2 * pi,
          rotationSpeed: (_rnd.nextDouble() - 0.5) * 0.2,
          spriteIndex: _rnd.nextInt(100),
        ),
      );
    }
  }

  void update(double screenHeight) {
    if (!isPlaying) return;
    
    const gravity = 0.3; // small gravity constant
    const friction = 0.99;

    for (int i = particles.length - 1; i >= 0; i--) {
      var p = particles[i];
      p.velocity = Offset(p.velocity.dx * friction, p.velocity.dy + gravity);
      p.position += p.velocity;
      p.rotation += p.rotationSpeed;

      // Clean up once particles fall off the bottom of the screen
      if (p.position.dy > screenHeight + 50) {
        particles.removeAt(i);
      }
    }

    if (particles.isEmpty) {
      isPlaying = false;
    }
  }
}

class ConfettiWidget extends StatefulWidget {
  final String spriteSheetPath;

  const ConfettiWidget({super.key, required this.spriteSheetPath});

  @override
  State<ConfettiWidget> createState() => _ConfettiWidgetState();
}

class _ConfettiWidgetState extends State<ConfettiWidget> with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  final ConfettiController _controller = ConfettiController();
  ui.Image? _spriteSheet;
  final List<Rect> _spriteRects = [];
  bool _isInit = false;

  @override
  void initState() {
    super.initState();
    _loadSpriteSheet();
    _ticker = createTicker(_tick);
  }

  Future<void> _loadSpriteSheet() async {
    try {
      final ByteData data = await rootBundle.load(widget.spriteSheetPath);
      final ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final ui.FrameInfo frameInfo = await codec.getNextFrame();
      final image = frameInfo.image;

      // Create 10x10 grid Rects
      final double spriteWidth = image.width / 10;
      final double spriteHeight = image.height / 10;
      for (int y = 0; y < 10; y++) {
        for (int x = 0; x < 10; x++) {
          _spriteRects.add(Rect.fromLTWH(x * spriteWidth, y * spriteHeight, spriteWidth, spriteHeight));
        }
      }

      if (mounted) {
        setState(() {
          _spriteSheet = image;
        });
      }
    } catch (e) {
      debugPrint("Failed to load confetti sprite sheet: $e");
    }
  }

  void _tick(Duration elapsed) {
    if (!_isInit) return;
    if (_controller.isPlaying) {
      setState(() {
        _controller.update(MediaQuery.of(context).size.height);
      });
    } else {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _spriteSheet?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_spriteSheet == null || _spriteRects.isEmpty) {
      return const SizedBox.expand();
    }
    
    // Once loaded, start the simulation precisely once
    if (!_isInit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_isInit) {
          setState(() {
            _isInit = true;
            _controller.play(MediaQuery.of(context).size);
            _ticker.start();
          });
        }
      });
      return const SizedBox.expand();
    }

    return RepaintBoundary(
      child: CustomPaint(
        painter: ConfettiPainter(
          particles: _controller.particles,
          spriteSheet: _spriteSheet!,
          spriteRects: _spriteRects,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class ConfettiPainter extends CustomPainter {
  final List<Particle> particles;
  final ui.Image spriteSheet;
  final List<Rect> spriteRects;

  ConfettiPainter({
    required this.particles,
    required this.spriteSheet,
    required this.spriteRects,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (particles.isEmpty) return;

    final List<RSTransform> transforms = [];
    final List<Rect> rects = [];

    // The half size of the single sprite layout
    final double scx = spriteRects[0].width / 2;
    final double scy = spriteRects[0].height / 2;

    for (final p in particles) {
      if (p.spriteIndex >= spriteRects.length) continue;

      final transform = RSTransform.fromComponents(
        rotation: p.rotation,
        scale: 1.0, // Can adjust scale variations here if necessary
        anchorX: scx,
        anchorY: scy,
        translateX: p.position.dx,
        translateY: p.position.dy,
      );

      transforms.add(transform);
      rects.add(spriteRects[p.spriteIndex]);
    }

    final paint = Paint()
      ..isAntiAlias = true
      ..filterQuality = FilterQuality.low;

    // Use high performance drawAtlas instead of iteratively drawing separate images
    canvas.drawAtlas(
      spriteSheet,
      transforms,
      rects,
      null, // Colors not used uniformly here
      null, // BlendMode inherently defaults to transparent
      null, // No CullRect specified for performance bounding
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant ConfettiPainter oldDelegate) => true; // Constantly ticking implies repaint
}
