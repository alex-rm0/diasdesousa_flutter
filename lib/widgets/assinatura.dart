import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Área para assinar com o dedo ou o rato.
///
/// Os traços ficam guardados em [tracos] (lista partilhada com o modelo), para
/// a assinatura poder ser redesenhada no relatório.
class AreaAssinatura extends StatefulWidget {
  const AreaAssinatura({
    super.key,
    required this.tracos,
    required this.aoMudarTamanho,
    required this.aoAlterar,
  });

  final List<List<Offset>> tracos;
  final ValueChanged<Size> aoMudarTamanho;
  final VoidCallback aoAlterar;

  @override
  State<AreaAssinatura> createState() => _AreaAssinaturaState();
}

class _AreaAssinaturaState extends State<AreaAssinatura> {
  void _comecar(Offset p) {
    setState(() => widget.tracos.add([p]));
  }

  void _continuar(Offset p) {
    if (widget.tracos.isEmpty) return;
    setState(() => widget.tracos.last.add(p));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final tamanho = Size(c.maxWidth, 170);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.aoMudarTamanho(tamanho);
        });
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: tamanho.width,
            height: tamanho.height,
            color: Cores.fundo,
            // Reconhecedor "ansioso": ganha o gesto ao ScrollView, para que
            // assinar na vertical não faça deslizar a página.
            child: RawGestureDetector(
              gestures: {
                EagerGestureRecognizer: GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                  EagerGestureRecognizer.new,
                  (_) {},
                ),
              },
              child: Listener(
                onPointerDown: (e) => _comecar(e.localPosition),
                onPointerMove: (e) => _continuar(e.localPosition),
                onPointerUp: (_) => widget.aoAlterar(),
                child: MouseRegion(
                  cursor: SystemMouseCursors.precise,
                  child: CustomPaint(
                    painter: PintorAssinatura(widget.tracos),
                    child: widget.tracos.isEmpty
                        ? const Center(
                            child: Text(
                              'Assine aqui com o dedo ou o rato',
                              style: TextStyle(color: Cores.textoSecundario),
                            ),
                          )
                        : const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class PintorAssinatura extends CustomPainter {
  PintorAssinatura(this.tracos, {this.cor = Cores.texto});

  final List<List<Offset>> tracos;
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = cor
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final t in tracos) {
      if (t.length == 1) {
        canvas.drawCircle(t.first, 1.4, p..style = PaintingStyle.fill);
        p.style = PaintingStyle.stroke;
        continue;
      }
      final path = Path()..moveTo(t.first.dx, t.first.dy);
      for (final pt in t.skip(1)) {
        path.lineTo(pt.dx, pt.dy);
      }
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
