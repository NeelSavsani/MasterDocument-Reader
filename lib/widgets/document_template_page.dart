import 'package:flutter/material.dart';
import 'package:masterdocumentreader/services/page_template_geometry.dart';

class DocumentTemplatePage extends StatelessWidget {
  const DocumentTemplatePage({
    super.key,
    required this.template,
    required this.pageColor,
  });

  final String template;
  final Color pageColor;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: pageColor,
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 9, offset: Offset(0, 3)),
        ],
      ),
      child: CustomPaint(
        painter: _DocumentTemplatePainter(template),
        child: const SizedBox.expand(),
      ),
    ),
  );
}

class _DocumentTemplatePainter extends CustomPainter {
  const _DocumentTemplatePainter(this.template);
  final String template;

  @override
  void paint(Canvas canvas, Size size) {
    for (final segment in PageTemplateGeometry.segmentsFor(template)) {
      final paint = Paint()
        ..color = switch (segment.stroke) {
          PageTemplateStroke.rule => const Color(0xFFC9CDD1),
          PageTemplateStroke.divider => const Color(0xFF9CA1A6),
          PageTemplateStroke.margin => const Color(0xFFE67C84),
        }
        ..strokeWidth = segment.stroke == PageTemplateStroke.rule ? .8 : 1;
      canvas.drawLine(
        Offset(segment.x1 * size.width, segment.y1 * size.height),
        Offset(segment.x2 * size.width, segment.y2 * size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DocumentTemplatePainter oldDelegate) =>
      template != oldDelegate.template;
}
