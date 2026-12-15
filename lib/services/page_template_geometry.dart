/// Proportional stroke geometry shared by the Create PDF preview and the PDF
/// page generator. Coordinates use a top-left origin and range from 0 to 1.
enum PageTemplateStroke { rule, divider, margin }

class PageTemplateSegment {
  const PageTemplateSegment(this.x1, this.y1, this.x2, this.y2, this.stroke);

  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final PageTemplateStroke stroke;
}

class PageTemplateGeometry {
  PageTemplateGeometry._();

  static const double _left = .12;
  static const double _right = .90;
  static const double _top = .11;
  static const double _bottom = .90;
  static const double _lineSpacing = .075;

  static List<PageTemplateSegment> segmentsFor(String template) {
    if (template == 'Blank') return const [];

    final segments = <PageTemplateSegment>[];
    if (template == 'Line' || template == 'Notes') {
      for (var y = _top; y < _bottom; y += _lineSpacing) {
        segments.add(
          PageTemplateSegment(_left, y, _right, y, PageTemplateStroke.rule),
        );
      }
    }

    if (template == 'Notes') {
      segments.add(
        const PageTemplateSegment(
          .25,
          _top,
          .25,
          _bottom,
          PageTemplateStroke.margin,
        ),
      );
    } else if (template == 'Cornell') {
      segments
        ..add(
          const PageTemplateSegment(
            .38,
            _top,
            .38,
            .76,
            PageTemplateStroke.divider,
          ),
        )
        ..add(
          const PageTemplateSegment(
            _left,
            .76,
            _right,
            .76,
            PageTemplateStroke.divider,
          ),
        );
    }
    return List.unmodifiable(segments);
  }
}
