import 'package:material_ui/material_ui.dart';
import '../domain/visit.dart';
import 'journal.dart';

const pine = Color(0xff143f3e),
    ink = Color(0xff152f30),
    cream = Color(0xfff7f5ec),
    leaf = Color(0xffd8e9d9),
    orange = Color(0xffffb260),
    muted = Color(0xff4f6862),
    brick = Color(0xff973c24);
const gap = SizedBox(height: 16), small = SizedBox(height: 8);
const heading = TextStyle(
  fontSize: 24,
  fontWeight: FontWeight.w800,
  letterSpacing: -0.7,
  height: 1.2,
);
const titleStyle = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.w700,
  height: 1.3,
);
const hint = TextStyle(fontSize: 14, color: muted, height: 1.45);

class Scope extends InheritedNotifier<Journal> {
  const Scope({super.key, required Journal journal, required super.child})
    : super(notifier: journal);
  static Journal of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Scope>()!.notifier!;
}

Future<T?> showPage<T>(BuildContext context, Widget page) =>
    Navigator.push<T>(context, MaterialPageRoute(builder: (_) => page));
Future<bool> ask(BuildContext context, String question, String action) =>
    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(question),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ).then((v) => v ?? false);

class Frame extends StatelessWidget {
  const Frame(
    this.title,
    this.children, {
    super.key,
    this.actions = const [],
    this.bottom,
    this.home = false,
  });
  final String title;
  final List<Widget> children, actions;
  final Widget? bottom;
  final bool home;
  Widget bound(Widget child) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 700),
      child: child,
    ),
  );
  @override
  Widget build(BuildContext context) {
    final j = Scope.of(context);
    return PopScope(
      canPop: !j.busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          centerTitle: false,
          leading: home
              ? const Padding(
                  padding: EdgeInsets.only(left: 15),
                  child: Icon(Icons.spa_outlined, size: 32, color: pine),
                )
              : null,
          actions: actions,
        ),
        body: SafeArea(
          child: Column(
            children: [
              if (j.busy)
                const LinearProgressIndicator(
                  semanticsLabel: 'Sincronizando con MobileLab',
                ),
              if (j.error != null)
                bound(
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    color: const Color(0xffffe2d7),
                    child: Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              j.error!,
                              style: const TextStyle(color: brick),
                            ),
                          ),
                        ),
                        if (home)
                          TextButton(
                            onPressed: j.busy ? null : j.load,
                            child: const Text('Reintentar'),
                          ),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: SingleChildScrollView(
                  key: ValueKey(title),
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
                  child: bound(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ...children,
                        gap,
                        const Center(
                          child: Text(
                            'Demo sintética  ·  MobileLab local',
                            style: hint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (bottom != null)
                bound(
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                    child: SizedBox(width: double.infinity, child: bottom!),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class Panel extends StatelessWidget {
  const Panel(this.child, {super.key, this.color = Colors.white, this.onTap});
  final Widget child;
  final Color color;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

class BannerBird extends StatelessWidget {
  const BannerBird(this.label, this.title, this.detail, {super.key});
  final String label, title, detail;
  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(16) > 21;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        color: pine,
      ),
      child: Stack(
        children: [
          if (!compact)
            const Positioned(
              right: -6,
              bottom: 0,
              child: CustomPaint(size: Size(145, 154), painter: Bird()),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(19, 22, compact ? 19 : 124, 22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 117),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: orange,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  small,
                  Text(
                    title,
                    style: heading.copyWith(color: cream, fontSize: 27),
                  ),
                  small,
                  Text(
                    detail,
                    style: const TextStyle(color: leaf, fontSize: 15),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Bird extends CustomPainter {
  const Bird();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 145, size.height / 154);
    final p = Paint()..isAntiAlias = true;
    void disk(double x, double y, double r, Color color) =>
        canvas.drawCircle(Offset(x, y), r, p..color = color);
    void shape(Color color, Path path) =>
        canvas.drawPath(path, p..color = color);
    const jade = Color(0xff45867b),
        blue = Color(0xff092f36),
        coral = Color(0xffef7041);
    disk(89, 67, 53, const Color(0xffffcf80));
    disk(28, 29, 2, leaf);
    disk(39, 14, 1.4, leaf);
    disk(135, 17, 2, orange);
    shape(
      jade,
      Path()
        ..moveTo(135, 145)
        ..quadraticBezierTo(92, 117, 98, 78)
        ..quadraticBezierTo(128, 98, 130, 125)
        ..quadraticBezierTo(121, 81, 150, 51)
        ..lineTo(154, 154)
        ..close(),
    );
    shape(
      leaf,
      Path()
        ..moveTo(78, 114)
        ..lineTo(147, 102)
        ..lineTo(147, 109)
        ..lineTo(8, 126)
        ..close(),
    );
    for (final x in [56.0, 77.0]) {
      canvas.drawLine(
        Offset(x, 97),
        Offset(x - 4, 115 - (x - 56) * .14),
        p
          ..color = blue
          ..strokeWidth = 3,
      );
    }
    shape(
      blue,
      Path()
        ..moveTo(83, 79)
        ..lineTo(135, 131)
        ..lineTo(119, 126)
        ..lineTo(120, 136)
        ..lineTo(65, 94)
        ..close(),
    );
    shape(
      coral,
      Path()
        ..moveTo(38, 53)
        ..quadraticBezierTo(19, 97, 60, 106)
        ..quadraticBezierTo(79, 110, 96, 91)
        ..lineTo(71, 51)
        ..close(),
    );
    disk(54, 51, 21, coral);
    shape(
      blue,
      Path()
        ..moveTo(33, 47)
        ..lineTo(14, 54)
        ..lineTo(35, 57)
        ..quadraticBezierTo(48, 70, 68, 54)
        ..lineTo(77, 45)
        ..quadraticBezierTo(61, 50, 33, 47),
    );
    disk(45, 51, 4.6, cream);
    disk(44, 51, 2.6, blue);
    shape(
      blue,
      Path()
        ..moveTo(59, 63)
        ..quadraticBezierTo(81, 39, 105, 99)
        ..quadraticBezierTo(52, 98, 59, 63),
    );
    shape(
      jade,
      Path()
        ..moveTo(65, 65)
        ..quadraticBezierTo(86, 63, 93, 91)
        ..quadraticBezierTo(72, 84, 65, 65),
    );
    shape(
      leaf,
      Path()
        ..moveTo(18, 125)
        ..quadraticBezierTo(0, 105, 4, 95)
        ..quadraticBezierTo(25, 101, 18, 125)
        ..moveTo(23, 124)
        ..quadraticBezierTo(35, 127, 33, 149)
        ..quadraticBezierTo(13, 145, 23, 124),
    );
  }

  @override
  bool shouldRepaint(Bird oldDelegate) => false;
}

IconData habitatIcon(String h) => switch (h) {
  'Parque' => Icons.park_outlined,
  'Balcón' => Icons.balcony_outlined,
  'Humedal' => Icons.water_outlined,
  _ => Icons.yard_outlined,
};

class Peaks extends StatelessWidget {
  const Peaks(this.v, {super.key, this.add});
  final Visit v;
  final ValueChanged<String>? add;
  @override
  Widget build(BuildContext context) {
    final rows = v.peaks;
    if (rows.isEmpty) {
      return const Panel(
        Text(
          'Sin avistamientos. Una salida también puede cerrarse sin registros.',
          style: hint,
        ),
      );
    }
    return Panel(
      Column(
        children: [
          for (final peak in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(peak.species, style: titleStyle),
                        small,
                        ExcludeSemantics(
                          child: LinearProgressIndicator(
                            value: peak.count / rows.first.count,
                            color: pine,
                            backgroundColor: leaf,
                            borderRadius: BorderRadius.circular(8),
                            minHeight: 6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    '${peak.count}',
                    semanticsLabel: 'Máximo ${peak.count}',
                    style: heading,
                  ),
                  if (add != null)
                    IconButton(
                      onPressed: () => add!(peak.species),
                      tooltip: 'Registrar ${peak.species}',
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
