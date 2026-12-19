// The comic-book look of the sign-up: thick ink outlines, hard shadows and a
// favela drawn in code (no photo or video, so it costs no mobile data).
// Moving parts stop when the phone asks for reduced motion.
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'ui.dart';

enum ComicTheme { gibi, grafite, noite }

const _black = Color(0xFF16130F);

class ComicColors {
  const ComicColors({
    required this.ink,
    required this.panel,
    required this.text,
    required this.soft,
    required this.field,
    required this.sky1,
    required this.sky2,
    required this.sun,
    required this.cloud,
    required this.ray1,
    required this.ray2,
    required this.go,
    required this.goText,
    required this.pick,
    required this.done,
    required this.houses,
    required this.window,
    required this.far,
    required this.ground,
    this.stars = false,
  });

  final Color ink, panel, text, soft, field, sky1, sky2, sun, cloud, ray1, ray2;
  final Color go, goText, pick, done, window, far, ground;
  final List<Color> houses;
  final bool stars;

  static const gibi = ComicColors(
    ink: _black,
    panel: Color(0xFFFFFDF3),
    text: _black,
    soft: Color(0xFF4D463B),
    field: Colors.white,
    sky1: Color(0xFF37B6FF),
    sky2: Color(0xFFC9F0FF),
    sun: Color(0xFFFFD23F),
    cloud: Colors.white,
    ray1: Color(0xFFFFD23F),
    ray2: Color(0xFFFFE98A),
    go: Color(0xFFD92D1F),
    goText: Colors.white,
    pick: Color(0xFFFFD23F),
    done: Color(0xFF12B76A),
    houses: [
      Color(0xFFEE4B2B), Color(0xFFFFB703), Color(0xFF2A9DF4),
      Color(0xFF3BB273), Color(0xFFFF7AA2), Color(0xFFF4E3C1),
    ],
    window: Color(0xFFBFE9FF),
    far: Color(0xFF8FD0EE),
    ground: Color(0xFF3BB273),
  );

  static const grafite = ComicColors(
    ink: _black,
    panel: Colors.white,
    text: _black,
    soft: Color(0xFF4D463B),
    field: Colors.white,
    sky1: Color(0xFFFF3D8B),
    sky2: Color(0xFFFFB648),
    sun: Color(0xFFFFF06A),
    cloud: Color(0xFFFFD9EA),
    ray1: Color(0xFF00C2B2),
    ray2: Color(0xFF4FE3D6),
    go: _black,
    goText: Color(0xFFC8FF3D),
    pick: Color(0xFFC8FF3D),
    done: Color(0xFFFF3D8B),
    houses: [
      Color(0xFF7B2FF7), Color(0xFF00C2B2), Color(0xFFFFE14D),
      Color(0xFFFF6B35), Color(0xFF2D5BFF), Color(0xFFFF9ED1),
    ],
    window: Color(0xFFFFF6C9),
    far: Color(0xFFD94A9A),
    ground: Color(0xFF4A1D8F),
  );

  static const noite = ComicColors(
    ink: Color(0xFF0B0720),
    panel: Color(0xFF251A4D),
    text: Colors.white,
    soft: Color(0xFFCFC5F2),
    field: Color(0xFF35276B),
    sky1: Color(0xFF140B38),
    sky2: Color(0xFF5B2A91),
    sun: Color(0xFFFFF4C7),
    cloud: Color(0xFF43308A),
    ray1: Color(0xFF6A3BD1),
    ray2: Color(0xFF8A5CF0),
    go: Color(0xFFFFD23F),
    goText: _black,
    pick: Color(0xFFFF7AC6),
    done: Color(0xFF4EE6A8),
    houses: [
      Color(0xFF54286F), Color(0xFF3C2F86), Color(0xFF2B4A8F),
      Color(0xFF6B2D62), Color(0xFF463A9C), Color(0xFF37306F),
    ],
    window: Color(0xFFFFD84D),
    far: Color(0xFF36226B),
    ground: Color(0xFF1D1145),
    stars: true,
  );

  static ComicColors of(ComicTheme t) => switch (t) {
        ComicTheme.gibi => gibi,
        ComicTheme.grafite => grafite,
        ComicTheme.noite => noite,
      };

  /// Text on a choice: the picked color is bright in every theme.
  Color onChoice(bool selected) => selected ? _black : text;

  BoxDecoration box({Color? fill, double radius = 16, double shadow = 4}) => BoxDecoration(
        color: fill ?? field,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: ink, width: 4),
        boxShadow: [BoxShadow(color: ink, offset: Offset(shadow, shadow))],
      );
}

/// Freezes the moving scene everywhere. Tests turn this on
/// (test/flutter_test_config.dart) so screens can settle.
bool comicStill = false;

bool _still(BuildContext context) => comicStill || MediaQuery.disableAnimationsOf(context);

/// [ms] milliseconds, or none when the phone asks for reduced motion.
Duration comicTime(BuildContext context, int ms) =>
    _still(context) ? Duration.zero : Duration(milliseconds: ms);

// ---------------------------------------------------------------- scene

/// Sky, drifting clouds, kites and the hillside behind [child].
class ComicScene extends StatefulWidget {
  const ComicScene({super.key, required this.colors, required this.child});
  final ComicColors colors;
  final Widget child;

  @override
  State<ComicScene> createState() => _ComicSceneState();
}

class _ComicSceneState extends State<ComicScene> with SingleTickerProviderStateMixin {
  late final _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 70), value: .4);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_still(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  static String _hex(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  @override
  Widget build(BuildContext context) {
    final c = widget.colors;
    final ink = _hex(c.ink);
    final cloud = SvgPicture.string(
        '<svg viewBox="0 0 170 76"><path d="M30 70q-26 0-24-22t28-18q6-26 34-24t32 24q8-12 26-6t14 24q24 0 22 12t-22 10z" fill="${_hex(c.cloud)}" stroke="$ink" stroke-width="4"/></svg>',
        width: 180);
    Widget kite(String a, String b) => SvgPicture.string(
        '<svg viewBox="0 0 80 150"><g stroke="$ink" stroke-width="4" stroke-linejoin="round"><path d="M40 4L74 44 40 92 6 44z" fill="$a"/><path d="M40 4L74 44H6z" fill="$b"/><path d="M40 4v88M40 92q-18 14 0 27t-4 27" fill="none"/></g></svg>',
        width: 58);
    Widget drifting(double top, double shift, double width) => Positioned(
          top: top,
          left: 0,
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, child) => Transform.translate(
                offset: Offset(-200 + ((_c.value + shift) % 1) * (width + 220), 0), child: child),
            child: cloud,
          ),
        );
    // 7 whole swings per loop, so the loop has no jump.
    Widget swinging(double left, double top, double shift, Widget child) => Positioned(
          left: left,
          top: top,
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, child) {
              final s = sin((_c.value * 7 + shift) * 2 * pi);
              return Transform.translate(
                  offset: Offset(s * 6, -s * 10),
                  child: Transform.rotate(angle: s * .18, child: child));
            },
            child: child,
          ),
        );
    return Stack(children: [
      Positioned.fill(
        child: ExcludeSemantics(
          child: IgnorePointer(
            child: LayoutBuilder(builder: (context, box) {
              final w = box.maxWidth, h = box.maxHeight;
              return Stack(children: [
                Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _Sky(c)))),
                Positioned.fill(
                  child: RepaintBoundary(
                    child: Stack(children: [
                      drifting(h * .08, 0, w),
                      drifting(h * .18, .45, w),
                      drifting(h * .03, .74, w),
                      swinging(w * .38, h * .015, 0, kite('#ee4b2b', '#ffd23f')),
                      swinging(w * .86, h * .24, .4, kite('#3bb273', '#ffffff')),
                    ]),
                  ),
                ),
                Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _Hill(c)))),
              ]);
            }),
          ),
        ),
      ),
      Positioned.fill(child: widget.child),
    ]);
  }
}

class _Sky extends CustomPainter {
  _Sky(this.c);
  final ComicColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas.drawRect(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [c.sky1, c.sky2],
            stops: const [0, .75],
          ).createShader(area));
    if (c.stars) {
      final r = Random(3);
      final star = Paint()..color = Colors.white;
      for (var i = 0; i < 45; i++) {
        canvas.drawCircle(Offset(r.nextDouble() * size.width, r.nextDouble() * size.height * .5),
            1 + r.nextDouble() * 1.6, star);
      }
    }
    final sun = Offset(size.width * .92 - 55, size.height * .07 + 55);
    canvas.drawCircle(sun, 55, Paint()..color = c.sun);
    canvas.drawCircle(
        sun,
        55,
        Paint()
          ..color = c.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5);
  }

  @override
  bool shouldRepaint(_Sky old) => old.c != c;
}

/// Houses drawn from a fixed seed, so the hill is the same every time.
class _Hill extends CustomPainter {
  _Hill(this.c);
  final ComicColors c;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final k = max(1500.0, size.width) / 1600;
    canvas.translate(size.width / 2 - 800 * k, size.height - 700 * k);
    canvas.scale(k);
    // Houses outside the screen are skipped, to spare simple phones.
    final left = 800 - size.width / 2 / k, right = 800 + size.width / 2 / k;
    const bottom = 700.0;
    final r = Random(11);
    final fill = Paint();
    final ink = Paint()
      ..color = c.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeJoin = StrokeJoin.round;
    final thin = Paint()
      ..color = c.ink
      ..strokeWidth = 2.5;

    fill.color = c.far;
    for (var x = 0.0; x < 1600; x += 70) {
      final y = 90 + sin(x / 200) * 70 + (x - 800).abs() * .1 + r.nextInt(40);
      canvas.drawRect(Rect.fromLTRB(x, y, x + 74, bottom), fill);
    }

    void block(Rect rect, Color color) {
      canvas.drawRect(rect, fill..color = color);
      canvas.drawRect(rect, ink);
    }

    for (final (base, bump) in const [(210, 0), (330, 2), (450, 4), (560, 1)]) {
      for (var x = -40.0; x < 1640;) {
        final b = base + sin(x / 230 + bump) * 55 + (x - 800).abs() * .1;
        final w = 78.0 + r.nextInt(51), h = 70.0 + r.nextInt(56);
        final y = b - h, color = c.houses[r.nextInt(c.houses.length)];
        final tank = r.nextDouble() < .4;
        final lit = [for (var i = 0; i < 15; i++) r.nextDouble() < .85];
        final step = 74.0 + r.nextInt(39);
        if (x + w + 10 > left && x - 10 < right) {
          block(Rect.fromLTRB(x, y, x + w, bottom + 10), color);
          if (tank) {
            final t = Path()
              ..addPolygon([
                Offset(x + 14, y - 9), Offset(x + 18, y - 36),
                Offset(x + 48, y - 36), Offset(x + 52, y - 9),
              ], true);
            canvas.drawPath(t, fill..color = const Color(0xFF2A78D4));
            canvas.drawPath(t, ink);
          }
          block(Rect.fromLTWH(x - 6, y - 9, w + 12, 13), c.houses[5]);
          final n = w > 100 ? 3 : 2;
          for (var row = 0; row < 5; row++) {
            for (var i = 0; i < n; i++) {
              if (!lit[row * 3 + i]) continue;
              final cx = x + w / (n + 1) * (i + 1), top = y + 18 + row * 42;
              block(Rect.fromLTWH(cx - 11, top, 22, 24), c.window);
              canvas.drawLine(Offset(cx, top), Offset(cx, top + 24), thin);
            }
          }
        }
        x += step;
      }
    }

    final ground = Path()
      ..moveTo(-10, 720)
      ..lineTo(-10, 655);
    for (var i = 0; i < 15; i++) {
      ground.relativeQuadraticBezierTo(60, i.isEven ? -30 : 30, 120, 0);
    }
    ground
      ..lineTo(1790, 720)
      ..close();
    canvas.drawPath(ground, fill..color = c.ground);
    canvas.drawPath(ground, ink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Hill old) => old.c != c;
}

// ---------------------------------------------------------------- stage

class _Rays extends CustomPainter {
  _Rays(this.c);
  final ComicColors c;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = c.ray2);
    final center = Offset(size.width / 2, size.height);
    final reach = size.width + size.height;
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = pi + i * pi / 10;
      path
        ..moveTo(center.dx, center.dy)
        ..lineTo(center.dx + cos(a) * reach, center.dy + sin(a) * reach)
        ..lineTo(center.dx + cos(a + pi / 20) * reach, center.dy + sin(a + pi / 20) * reach)
        ..close();
    }
    canvas.drawPath(path, Paint()..color = c.ray1);
  }

  @override
  bool shouldRepaint(_Rays old) => old.c != c;
}

/// The character on sunrays with a speech bubble. A new [beat] makes it hop.
class ComicStage extends StatelessWidget {
  const ComicStage({
    super.key,
    required this.colors,
    required this.image,
    required this.says,
    required this.beat,
    required this.height,
    required this.centered,
  });

  final ComicColors colors;
  final String image, says;
  final int beat;
  final double height;

  /// Centered on the first step; beside the bubble on the others.
  final bool centered;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: comicTime(context, 300),
        curve: Curves.easeOut,
        height: height,
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.ink, width: 4))),
        child: CustomPaint(
          painter: _Rays(colors),
          child: Stack(fit: StackFit.expand, children: [
            AnimatedAlign(
              duration: comicTime(context, 300),
              curve: Curves.easeOut,
              alignment: Alignment(centered ? 0 : -.8, 1),
              child: FractionallySizedBox(
                heightFactor: .93,
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(beat),
                  tween: Tween(begin: 0, end: 1),
                  duration: comicTime(context, 650),
                  curve: Curves.easeOutBack,
                  builder: (_, v, child) => Transform.translate(
                    offset: Offset(0, (1 - v) * height),
                    child: Transform.rotate(angle: (v - 1) * .35, child: child),
                  ),
                  child: Image.asset(image,
                      key: const Key('stage-character'),
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomCenter,
                      filterQuality: FilterQuality.medium,
                      excludeFromSemantics: true),
                ),
              ),
            ),
            Positioned(
              right: 10,
              top: 12,
              child: TweenAnimationBuilder<double>(
                key: ValueKey('$beat$says'),
                tween: Tween(begin: 0, end: 1),
                duration: comicTime(context, 350),
                curve: Curves.easeOutBack,
                builder: (_, v, child) =>
                    Transform.scale(scale: v, alignment: Alignment.bottomLeft, child: child),
                child: _Bubble(says, maxWidth: centered ? 128 : 178),
              ),
            ),
          ]),
        ),
      );
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.text, {required this.maxWidth});
  final String text;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: CustomPaint(
          painter: _BubbleShape(),
          child: Container(
            constraints: BoxConstraints(maxWidth: maxWidth),
            padding: const EdgeInsets.fromLTRB(13, 10, 13, 24),
            child: Text(text, style: ts(14, 18, b, _black)),
          ),
        ),
      );
}

/// Always black on white, so it reads the same in every theme.
class _BubbleShape extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final body = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Rect.fromLTWH(2, 2, size.width - 4, size.height - 18), const Radius.circular(16)));
    final tail = Path()
      ..moveTo(20, size.height - 20)
      ..lineTo(16, size.height - 2)
      ..lineTo(38, size.height - 20)
      ..close();
    final all = Path.combine(PathOperation.union, body, tail);
    canvas.drawPath(all, Paint()..color = Colors.white);
    canvas.drawPath(
        all,
        Paint()
          ..color = _black
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(_BubbleShape old) => false;
}

// ---------------------------------------------------------------- controls

/// A comic box that sinks into its shadow while pressed.
class ComicButton extends StatefulWidget {
  const ComicButton({
    super.key,
    required this.colors,
    required this.label,
    required this.onTap,
    required this.child,
    this.selected,
    this.fill,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  });

  final ComicColors colors;
  final String label;
  final VoidCallback onTap;
  final Widget child;

  /// Null for plain buttons, true or false for choices.
  final bool? selected;
  final Color? fill;
  final EdgeInsets padding;

  @override
  State<ComicButton> createState() => _ComicButtonState();
}

class _ComicButtonState extends State<ComicButton> {
  bool down = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.colors;
    return Listener(
      onPointerDown: (_) => setState(() => down = true),
      onPointerUp: (_) => setState(() => down = false),
      onPointerCancel: (_) => setState(() => down = false),
      child: Tap(
        label: widget.label,
        selected: widget.selected,
        onTap: widget.onTap,
        child: ExcludeSemantics(
          child: AnimatedContainer(
            duration: comicTime(context, 80),
            transform: Matrix4.translationValues(down ? 4 : 0, down ? 4 : 0, 0),
            padding: widget.padding,
            decoration: c.box(
                fill: widget.fill ?? (widget.selected == true ? c.pick : c.field),
                shadow: down ? 0 : 4),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Equal choices, [perRow] on each line.
class ComicChips extends StatelessWidget {
  const ComicChips({
    super.key,
    required this.colors,
    required this.options,
    required this.value,
    required this.label,
    required this.onChanged,
    this.perRow = 4,
  });

  final ComicColors colors;
  final List<int> options;
  final int? value;
  final String Function(int) label;
  final ValueChanged<int> onChanged;
  final int perRow;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) => Wrap(spacing: 10, runSpacing: 10, children: [
          for (final o in options)
            SizedBox(
              width: ((box.maxWidth - 10 * (perRow - 1)) / perRow).floorToDouble(),
              child: ComicButton(
                colors: colors,
                label: label(o),
                selected: o == value,
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 11),
                onTap: () => onChanged(o),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label(o), style: ts(16, 20, xb, colors.onChoice(o == value))),
                ),
              ),
            ),
        ]),
      );
}

class ComicField extends StatelessWidget {
  const ComicField({
    super.key,
    required this.colors,
    required this.label,
    required this.controller,
    required this.maxLength,
    this.hint,
    this.obscure = false,
    this.onSubmitted,
  });

  final ComicColors colors;
  final String label;
  final String? hint;
  final TextEditingController controller;
  final int maxLength;
  final bool obscure;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder line(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: color, width: 4));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ExcludeSemantics(child: Text(label, style: ts(14, 18, b, colors.text))),
      const SizedBox(height: 5),
      Semantics(
        label: label,
        child: TextField(
          controller: controller,
          obscureText: obscure,
          autocorrect: false,
          enableSuggestions: !obscure,
          inputFormatters: [LengthLimitingTextInputFormatter(maxLength)],
          style: ts(16, 20, b, colors.text),
          cursorColor: colors.text,
          onSubmitted: onSubmitted,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: colors.field,
            contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
            enabledBorder: line(colors.ink),
            focusedBorder: line(const Color(0xFF2A9DF4)),
            hintText: hint,
            hintStyle: ts(14, 20, md, colors.soft),
          ),
        ),
      ),
    ]);
  }
}

/// Big yellow text with an ink outline, for the logo.
class OutlinedTitle extends StatelessWidget {
  const OutlinedTitle(this.text, {super.key, required this.ink});
  final String text;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final base = ts(27, 34, xb, const Color(0xFFFFD23F));
    return Stack(children: [
      ExcludeSemantics(
        child: Text(text,
            style: TextStyle(
                fontFamily: base.fontFamily,
                fontSize: base.fontSize,
                height: base.height,
                fontWeight: base.fontWeight,
                letterSpacing: base.letterSpacing,
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 7
                  ..strokeJoin = StrokeJoin.round
                  ..color = ink)),
      ),
      Text(text, style: base),
    ]);
  }
}

/// Paper bits that fall once.
class Confetti extends StatelessWidget {
  const Confetti({super.key});

  @override
  Widget build(BuildContext context) => _still(context)
      ? const SizedBox.shrink()
      : IgnorePointer(
          child: ExcludeSemantics(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 3000),
              builder: (_, v, _) => CustomPaint(size: Size.infinite, painter: _Bits(v)),
            ),
          ),
        );
}

class _Bits extends CustomPainter {
  _Bits(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    final r = Random(5);
    final ink = Paint()
      ..color = _black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var i = 0; i < 50; i++) {
      final x = r.nextDouble() * size.width;
      final delay = r.nextDouble() * .25, spin = r.nextDouble() * 9;
      final p = ((t - delay) / .75).clamp(0.0, 1.0);
      if (p == 0) continue;
      canvas.save();
      canvas.translate(x, -20 + p * p * (size.height + 50));
      canvas.rotate(spin + p * 9);
      const bit = Rect.fromLTWH(-6, -9, 12, 18);
      canvas.drawRect(bit, Paint()..color = ComicColors.gibi.houses[i % 5]);
      canvas.drawRect(bit, ink);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Bits old) => old.t != t;
}
