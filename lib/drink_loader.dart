import 'package:flutter/material.dart';
import 'dart:math' as math;

class DrinkLoader extends StatefulWidget {
  final double width;
  final double height;
  final Color outlineColor;
  final Color liquidColor;
  final Duration animationDuration;
  final Widget? logoWidget;

  const DrinkLoader({
    Key? key,
    this.width = 150,
    this.height = 280,
    this.outlineColor = Colors.black,
    this.liquidColor = const Color(0xFF224B8B),
    this.animationDuration = const Duration(milliseconds: 3500),
    this.logoWidget,
  }) : super(key: key);

  @override
  _DrinkLoaderState createState() => _DrinkLoaderState();
}

class _DrinkLoaderState extends State<DrinkLoader>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _waveController;

  late Animation<double> _outlineAnimation;
  late Animation<double> _liquidAnimation;
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoFadeAnimation;

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    // Phase 1: 0.0 - 0.4 interval
    _outlineAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeInOut),
      ),
    );

    // Phase 2: 0.3 - 0.8 interval
    _liquidAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.3, 0.8, curve: Curves.easeInOut),
      ),
    );

    // Phase 3: 0.8 - 1.0 interval
    _logoScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(
          0.8,
          1.0,
          curve: Curves.elasticOut,
        ), // Adds a pop effect
      ),
    );

    _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.8, 1.0, curve: Curves.easeIn),
      ),
    );

    _mainController.forward();

    // Optional loop for demonstration:
    _mainController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) {
            _mainController.reset();
            _mainController.forward();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  Path _getCupInteriorPath(Size size) {
    final double cupWidthTop = size.width * 0.65;
    final double cupWidthBottom = size.width * 0.5;
    final double cupHeight = size.height * 0.6;

    final double startXTop = (size.width - cupWidthTop) / 2;
    final double startXBottom = (size.width - cupWidthBottom) / 2;
    final double topY = size.height * 0.3;
    final double bottomY = topY + cupHeight;

    Path path = Path();
    path.moveTo(startXTop, topY);
    path.lineTo(startXBottom, bottomY - 10);
    path.quadraticBezierTo(startXBottom, bottomY, startXBottom + 10, bottomY);
    path.lineTo(startXBottom + cupWidthBottom - 10, bottomY);
    path.quadraticBezierTo(
      startXBottom + cupWidthBottom,
      bottomY,
      startXBottom + cupWidthBottom,
      bottomY - 10,
    );
    path.lineTo(startXTop + cupWidthTop, topY);
    path.lineTo(startXTop, topY); // Close loop
    return path;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: AnimatedBuilder(
        animation: Listenable.merge([_mainController, _waveController]),
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              // Liquid wrapper behind outlines, inside ClipPath
              ClipPath(
                clipper: _CupInteriorClipper(
                  path: _getCupInteriorPath(Size(widget.width, widget.height)),
                ),
                child: CustomPaint(
                  size: Size(widget.width, widget.height),
                  painter: WaveLiquidPainter(
                    liquidLevel: _liquidAnimation.value,
                    waveOffset: _waveController.value * 2 * math.pi,
                    liquidColor: widget.liquidColor,
                  ),
                ),
              ),

              // Outlines drawn over the liquid edges
              CustomPaint(
                size: Size(widget.width, widget.height),
                painter: OutlinePainter(
                  progress: _outlineAnimation.value,
                  outlineColor: widget.outlineColor,
                ),
              ),

              // Logo positioned at center of cup body
              if (_logoScaleAnimation.value > 0.0)
                Transform.translate(
                  offset: Offset(
                    0,
                    widget.height * 0.1,
                  ), // Shifting down because Stack center is 0.5, Cup body center is 0.6
                  child: FadeTransition(
                    opacity: _logoFadeAnimation,
                    child: ScaleTransition(
                      scale: _logoScaleAnimation,
                      child: SizedBox(
                        width: widget.width * 0.35,
                        height: widget.width * 0.35,
                        child:
                            widget.logoWidget ??
                            CustomPaint(
                              size: Size(
                                widget.width * 0.35,
                                widget.width * 0.35,
                              ),
                              painter: LogoPainter(),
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

class _CupInteriorClipper extends CustomClipper<Path> {
  final Path path;
  _CupInteriorClipper({required this.path});

  @override
  Path getClip(Size size) => path;

  @override
  bool shouldReclip(covariant _CupInteriorClipper oldClipper) =>
      oldClipper.path != path;
}

class OutlinePainter extends CustomPainter {
  final double progress;
  final Color outlineColor;

  OutlinePainter({required this.progress, required this.outlineColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0.0) return;

    final paint = Paint()
      ..color = outlineColor
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final double cupWidthTop = size.width * 0.65;
    final double cupWidthBottom = size.width * 0.5;
    final double cupHeight = size.height * 0.6;

    final double startXTop = (size.width - cupWidthTop) / 2;
    final double startXBottom = (size.width - cupWidthBottom) / 2;
    final double topY = size.height * 0.3;
    final double bottomY = topY + cupHeight;

    Path fullPath = Path();

    // 1. Cup Outline (similar to interior but open at top)
    fullPath.moveTo(startXTop, topY);
    fullPath.lineTo(startXBottom, bottomY - 10);
    fullPath.quadraticBezierTo(
      startXBottom,
      bottomY,
      startXBottom + 10,
      bottomY,
    );
    fullPath.lineTo(startXBottom + cupWidthBottom - 10, bottomY);
    fullPath.quadraticBezierTo(
      startXBottom + cupWidthBottom,
      bottomY,
      startXBottom + cupWidthBottom,
      bottomY - 10,
    );
    fullPath.lineTo(startXTop + cupWidthTop, topY);

    // 2. Ground Line
    final double groundY = bottomY + 2;
    fullPath.moveTo(startXBottom, groundY);
    fullPath.lineTo(startXBottom + cupWidthBottom + 20, groundY);

    // 3. Lid Bottom Tier (Rectangle overhanging)
    final double lidOverhang = 8.0;
    final double lidTier1Height = 8.0;
    final double lid1Left = startXTop - lidOverhang;
    final double lid1Right = startXTop + cupWidthTop + lidOverhang;
    final double lid1Top = topY - lidTier1Height;

    fullPath.moveTo(lid1Left, topY);
    fullPath.lineTo(lid1Left, lid1Top);
    fullPath.lineTo(lid1Right, lid1Top);
    fullPath.lineTo(lid1Right, topY);
    fullPath.lineTo(lid1Left, topY);

    // 4. Lid Top Tier (Slightly narrower Trapezoid)
    final double lidTier2Height = 12.0;
    final double lid2Inset = 12.0;
    final double lid2Left = startXTop + lid2Inset;
    final double lid2Right = startXTop + cupWidthTop - lid2Inset;
    final double lid2Top = lid1Top - lidTier2Height;

    fullPath.moveTo(lid2Left, lid1Top);
    fullPath.lineTo(lid2Left + 4, lid2Top);
    fullPath.lineTo(lid2Right - 4, lid2Top);
    fullPath.lineTo(lid2Right, lid1Top);

    // 5. Bent Straw sticking out from right side of lid tier 2
    final double sL1x = lid2Right - 35;
    final double sL1y = lid2Top;

    final double sL2x = sL1x + 6;
    final double sL2y = sL1y - 30;

    final double sL3x = sL2x + 18;
    final double sL3y = sL2y - 6;

    // Right side points computed using exact normal vectors for uniform 8px thickness
    final double sR1x = sL1x + 8.0;
    final double sR1y = sL1y;

    final double sR2x = sL1x + 14.5;
    final double sR2y = sL1y - 25.0;

    final double sR3x = sL1x + 24.5;
    final double sR3y = sL1y - 28.4;

    fullPath.moveTo(sL1x, sL1y);
    fullPath.lineTo(sL2x, sL2y);
    fullPath.lineTo(sL3x, sL3y);
    fullPath.lineTo(sR3x, sR3y);
    fullPath.lineTo(sR2x, sR2y);
    fullPath.lineTo(sR1x, sR1y);

    // Render path incrementally with PathMetrics based on progress
    for (final metric in fullPath.computeMetrics()) {
      final extractPath = metric.extractPath(0.0, metric.length * progress);
      canvas.drawPath(extractPath, paint);
    }
  }

  @override
  bool shouldRepaint(covariant OutlinePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class WaveLiquidPainter extends CustomPainter {
  final double liquidLevel;
  final double waveOffset;
  final Color liquidColor;

  WaveLiquidPainter({
    required this.liquidLevel,
    required this.waveOffset,
    required this.liquidColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (liquidLevel == 0.0) return;

    final paint = Paint()
      ..color = liquidColor
      ..style = PaintingStyle.stroke
      ..style = PaintingStyle.fill;

    final double cupHeight = size.height * 0.6;
    final double topY = size.height * 0.3;
    final double bottomY = topY + cupHeight;

    // The liquid rises from bottomY down to topY.
    // To ensure the clip doesn't cut the top of the wave into a flat line,
    // we stop rising the base exactly waveAmplitude below topY.
    const double waveAmplitude = 5.0;
    final currentLiquidHeight = (cupHeight - waveAmplitude) * liquidLevel;
    final currentBaseY = bottomY - currentLiquidHeight;

    Path liquidPath = Path();

    // To make a continuous rolling sine wave:
    final double waveFrequency = size.width;

    liquidPath.moveTo(0, currentBaseY);

    for (double dx = 0.0; dx <= size.width; dx += 1.0) {
      final dy =
          currentBaseY +
          waveAmplitude *
              math.sin((dx / waveFrequency * 1.2 * math.pi) + waveOffset);
      liquidPath.lineTo(dx, dy);
    }

    liquidPath.lineTo(size.width, bottomY);
    liquidPath.lineTo(0, bottomY);
    liquidPath.close();

    canvas.drawPath(liquidPath, paint);
  }

  @override
  bool shouldRepaint(covariant WaveLiquidPainter oldDelegate) {
    return oldDelegate.liquidLevel != liquidLevel ||
        oldDelegate.waveOffset != waveOffset;
  }
}

class LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final topPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    final bottomPaint = Paint()
      ..color = const Color(0xFF224B8B)
      ..style = PaintingStyle.fill;

    // Creating top and bottom halves split by a sine wave
    Path topPath = Path();
    Path bottomPath = Path();

    for (double x = 0; x <= size.width; x++) {
      double normalizedX = (x / size.width) * 2 * math.pi;
      double yWave = center.dy + (math.sin(normalizedX) * radius * 0.25);

      if (x == 0) {
        topPath.moveTo(x, yWave);
        bottomPath.moveTo(x, yWave);
      } else {
        topPath.lineTo(x, yWave);
        bottomPath.lineTo(x, yWave);
      }
    }

    topPath.lineTo(size.width, 0);
    topPath.lineTo(0, 0);
    topPath.close();

    bottomPath.lineTo(size.width, size.height);
    bottomPath.lineTo(0, size.height);
    bottomPath.close();

    // Clip to circle and draw backgrounds
    canvas.save();
    Path clipCircle = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    canvas.clipPath(clipCircle);
    canvas.drawPath(topPath, topPaint);
    canvas.drawPath(bottomPath, bottomPaint);
    canvas.restore();

    // Swooping wavy white line in the middle
    final wavePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    Path waveLine = Path();
    for (double x = 0; x <= size.width; x++) {
      double normalizedX = (x / size.width) * 2 * math.pi;
      double yWave = center.dy + (math.sin(normalizedX) * radius * 0.25);
      if (x == 0) {
        waveLine.moveTo(x, yWave);
      } else {
        waveLine.lineTo(x, yWave);
      }
    }

    canvas.save();
    canvas.clipPath(clipCircle);
    canvas.drawPath(waveLine, wavePaint);
    canvas.restore();

    // White Border around the whole logo
    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke;

    // Draw slightly inside to prevent getting clipped if container cuts exactly on bounds
    canvas.drawCircle(center, radius - 2.0, borderPaint);
  }

  @override
  bool shouldRepaint(covariant LogoPainter oldDelegate) => false;
}
