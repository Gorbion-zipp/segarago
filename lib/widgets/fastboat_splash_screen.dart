import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FastBoatSplashScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const FastBoatSplashScreen({
    super.key,
    required this.onFinished,
  });

  @override
  State<FastBoatSplashScreen> createState() => _FastBoatSplashScreenState();
}

class _FastBoatSplashScreenState extends State<FastBoatSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _bgScale;
  late final Animation<double> _waveProgress;
  late final Animation<double> _boatSlide;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;
  bool _hasCompleted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );

    _bgScale = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.32, curve: Curves.easeOutCubic),
      ),
    );

    _waveProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.15, 0.72, curve: Curves.easeInOutCubic),
      ),
    );

    _boatSlide = Tween<double>(begin: -0.35, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.22, 0.74, curve: Curves.easeOutBack),
      ),
    );

    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.55, 0.86, curve: Curves.easeOut),
      ),
    );

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.55, 0.88, curve: Curves.easeOutCubic),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_hasCompleted) {
        _hasCompleted = true;
        Future<void>.delayed(const Duration(milliseconds: 240), () {
          if (mounted) widget.onFinished();
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      if (!_hasCompleted) {
        _hasCompleted = true;
        _controller.value = 1.0;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onFinished();
        });
      }
    } else if (_controller.status == AnimationStatus.dismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF0E1721), Color(0xFF325372)]
                : const [AppColors.santoriniDeep, AppColors.santoriniSky],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.scale(
                      scale: _bgScale.value,
                      child: Container(
                        width: 124,
                        height: 124,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          color: Colors.white.withValues(alpha: 0.14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.28),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.22),
                              blurRadius: 28,
                              offset: const Offset(0, 14),
                            ),
                          ],
                        ),
                        child: CustomPaint(
                          size: const Size(124, 124),
                          painter: _FastBoatLogoPainter(
                            waveProgress: _waveProgress.value,
                            boatOffset: _boatSlide.value,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SlideTransition(
                      position: _textSlide,
                      child: Opacity(
                        opacity: _textOpacity.value,
                        child: const Column(
                          children: [
                            Text(
                              'SegaraGo',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Tiket Fast Boat Sanur ↔ Nusa Penida',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Colors.white70,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _FastBoatLogoPainter extends CustomPainter {
  final double waveProgress;
  final double boatOffset;

  _FastBoatLogoPainter({
    required this.waveProgress,
    required this.boatOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(28),
      ),
    );

    // Draw animated sky-blue wave ribbon
    final wavePaint = Paint()
      ..color = AppColors.santoriniSky.withValues(alpha: 0.9)
      ..style = PaintingStyle.fill;

    final wavePath = Path();
    final baseY = h * 0.64;
    wavePath.moveTo(0, h);
    for (double x = 0; x <= w; x += 2) {
      final phase = (x / w) * math.pi * 2 + (waveProgress * math.pi * 1.5);
      final y = baseY + math.sin(phase) * 6;
      wavePath.lineTo(x, y);
    }
    wavePath.lineTo(w, h);
    wavePath.close();
    canvas.drawPath(wavePath, wavePaint);

    // Draw crisp white wave crest line
    final crestPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final crestPath = Path();
    for (double x = w * 0.14; x <= w * 0.86; x += 2) {
      final phase = (x / w) * math.pi * 2 + (waveProgress * math.pi * 1.5);
      final y = baseY + 14 + math.sin(phase + 0.8) * 3.5;
      if (x == w * 0.14) {
        crestPath.moveTo(x, y);
      } else {
        crestPath.lineTo(x, y);
      }
    }
    canvas.drawPath(crestPath, crestPaint);

    // Draw sleek minimalist speedboat silhouette gliding in
    canvas.translate(boatOffset * w, math.sin(waveProgress * math.pi * 2) * 2.2);

    final hullPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final hull = Path()
      ..moveTo(w * 0.22, h * 0.56)
      ..lineTo(w * 0.78, h * 0.56)
      ..lineTo(w * 0.86, h * 0.45)
      ..lineTo(w * 0.28, h * 0.45)
      ..close();
    canvas.drawPath(hull, hullPaint);

    final cabin = Path()
      ..moveTo(w * 0.34, h * 0.45)
      ..lineTo(w * 0.66, h * 0.45)
      ..lineTo(w * 0.56, h * 0.34)
      ..lineTo(w * 0.39, h * 0.34)
      ..close();
    canvas.drawPath(cabin, hullPaint);

    // Small deep blue cabin window accent
    final windowPaint = Paint()
      ..color = AppColors.santoriniDeep
      ..style = PaintingStyle.fill;

    final window = Path()
      ..moveTo(w * 0.44, h * 0.43)
      ..lineTo(w * 0.60, h * 0.43)
      ..lineTo(w * 0.54, h * 0.37)
      ..lineTo(w * 0.46, h * 0.37)
      ..close();
    canvas.drawPath(window, windowPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FastBoatLogoPainter oldDelegate) {
    return oldDelegate.waveProgress != waveProgress ||
        oldDelegate.boatOffset != boatOffset;
  }
}
