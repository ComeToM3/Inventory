import 'package:flutter/material.dart';

/// Design reference for the static ScoopInventoryBox identity.
abstract final class ScoopInventoryBoxSpec {
  /// Android 12+ splash icon canvas, in logical pixels (dp).
  static const launchCanvasDp = 288.0;

  /// Visible circle of the Android 12+ splash icon without icon background.
  static const launchSafeDiameterDp = 192.0;

  /// Inset that keeps visor corners and halo inside [launchSafeDiameterDp],
  /// with a moderately smaller startup mark.
  static const launchCanvasPad = 0.292;

  /// mdpi splash raster equals the 288 dp splash canvas.
  static const splashRasterPx = 288;

  static double get launchIdentityDp =>
      launchCanvasDp * (1 - 2 * launchCanvasPad);

  static const cubeHalfExtent = 1.0;
  static const cubeToFrameWidth = 2 / 3;
  static const strokeToFrame = 0.078;
  static const cornerArmToFrame = 0.20;
  static const haloWidthToStroke = 1.42;
  static const haloBlurToStroke = 0.42;
  static const haloOpacity = 0.70;
  static const faceFillOpacity = 0.16;
  static const restPadding = 1.14;

  static double get restCubeWidth =>
      4 * cubeHalfExtent * 0.8660254037844386;

  static double get restFrameSide => restCubeWidth / cubeToFrameWidth;

  static double get restStrokeWidth => restFrameSide * strokeToFrame;
}

class ScoopInventoryBoxPainter extends CustomPainter {
  const ScoopInventoryBoxPainter({
    required this.strokeColor,
    required this.glowColor,
    required this.identitySize,
    this.showHalo = true,
  });

  final Color strokeColor;
  final Color glowColor;
  final double identitySize;
  final bool showHalo;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width / 2, size.height / 2);
    final scale =
        identitySize /
        (ScoopInventoryBoxSpec.restFrameSide *
            ScoopInventoryBoxSpec.restPadding);
    final stroke = ScoopInventoryBoxSpec.restStrokeWidth * scale;

    canvas.save();
    canvas.translate(origin.dx, origin.dy);

    _paintCube(canvas, scale, stroke);
    _paintCorners(canvas, scale, stroke);

    canvas.restore();
  }

  void _paintCube(Canvas canvas, double scale, double stroke) {
    final cube = _cubeVertices();
    final vertices = [for (final vertex in cube) _project(vertex, scale)];
    const camera = _Vec3(1, 1, 1);

    final faces = <_FaceDraw>[];
    for (final face in _cubeFaces) {
      final a = cube[face[0]];
      final b = cube[face[1]];
      final c = cube[face[2]];
      final normal = (b - a).cross(c - a);
      if (normal.dot(camera) <= 0) continue;
      faces.add(
        _FaceDraw(
          face,
          ((a + b + c + cube[face[3]]) * 0.25).dot(camera),
        ),
      );
    }
    faces.sort((a, b) => a.depth.compareTo(b.depth));

    final visibleEdges = <_Edge>{};
    for (final face in faces) {
      final path = Path()
        ..moveTo(vertices[face.indices[0]].dx, vertices[face.indices[0]].dy);
      for (var i = 1; i < 4; i++) {
        path.lineTo(vertices[face.indices[i]].dx, vertices[face.indices[i]].dy);
      }
      path.close();
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.fill
          ..color = glowColor.withValues(
            alpha: ScoopInventoryBoxSpec.faceFillOpacity,
          ),
      );
      for (var i = 0; i < 4; i++) {
        visibleEdges.add(_Edge(face.indices[i], face.indices[(i + 1) % 4]));
      }
    }

    final edgePath = Path();
    for (final edge in visibleEdges) {
      edgePath
        ..moveTo(vertices[edge.a].dx, vertices[edge.a].dy)
        ..lineTo(vertices[edge.b].dx, vertices[edge.b].dy);
    }
    if (showHalo) _strokeGlow(canvas, edgePath, stroke);
    canvas.drawPath(edgePath, _strokePaint(strokeColor, stroke));
  }

  void _paintCorners(Canvas canvas, double scale, double stroke) {
    final half = ScoopInventoryBoxSpec.restFrameSide * scale / 2;
    final arm =
        ScoopInventoryBoxSpec.restFrameSide *
        ScoopInventoryBoxSpec.cornerArmToFrame *
        scale;
    final path = Path()
      ..moveTo(-half, -half + arm)
      ..lineTo(-half, -half)
      ..lineTo(-half + arm, -half)
      ..moveTo(half - arm, -half)
      ..lineTo(half, -half)
      ..lineTo(half, -half + arm)
      ..moveTo(half, half - arm)
      ..lineTo(half, half)
      ..lineTo(half - arm, half)
      ..moveTo(-half + arm, half)
      ..lineTo(-half, half)
      ..lineTo(-half, half - arm);
    if (showHalo) _strokeGlow(canvas, path, stroke);
    canvas.drawPath(path, _strokePaint(strokeColor, stroke));
  }

  void _strokeGlow(Canvas canvas, Path path, double stroke) {
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = stroke * ScoopInventoryBoxSpec.haloWidthToStroke
        ..color = glowColor.withValues(alpha: ScoopInventoryBoxSpec.haloOpacity)
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          stroke * ScoopInventoryBoxSpec.haloBlurToStroke,
        ),
    );
  }

  Paint _strokePaint(Color color, double stroke) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = stroke
    ..color = color;

  @override
  bool shouldRepaint(covariant ScoopInventoryBoxPainter oldDelegate) =>
      oldDelegate.strokeColor != strokeColor ||
      oldDelegate.glowColor != glowColor ||
      oldDelegate.identitySize != identitySize ||
      oldDelegate.showHalo != showHalo;
}

class _FaceDraw {
  const _FaceDraw(this.indices, this.depth);
  final List<int> indices;
  final double depth;
}

class _Edge {
  const _Edge(int a, int b) : a = a < b ? a : b, b = a < b ? b : a;
  final int a;
  final int b;

  @override
  bool operator ==(Object other) =>
      other is _Edge && other.a == a && other.b == b;

  @override
  int get hashCode => Object.hash(a, b);
}

class _Vec3 {
  const _Vec3(this.x, this.y, this.z);
  final double x;
  final double y;
  final double z;

  _Vec3 operator +(_Vec3 o) => _Vec3(x + o.x, y + o.y, z + o.z);
  _Vec3 operator -(_Vec3 o) => _Vec3(x - o.x, y - o.y, z - o.z);
  _Vec3 operator *(double s) => _Vec3(x * s, y * s, z * s);
  double dot(_Vec3 o) => x * o.x + y * o.y + z * o.z;
  _Vec3 cross(_Vec3 o) =>
      _Vec3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
}

List<_Vec3> _cubeVertices() {
  final h = ScoopInventoryBoxSpec.cubeHalfExtent;
  return [
    _Vec3(-h, -h, -h),
    _Vec3(h, -h, -h),
    _Vec3(h, h, -h),
    _Vec3(-h, h, -h),
    _Vec3(-h, -h, h),
    _Vec3(h, -h, h),
    _Vec3(h, h, h),
    _Vec3(-h, h, h),
  ];
}

const _cubeFaces = <List<int>>[
  [3, 2, 6, 7],
  [0, 4, 5, 1],
  [1, 5, 6, 2],
  [0, 3, 7, 4],
  [4, 7, 6, 5],
  [0, 1, 2, 3],
];

Offset _project(_Vec3 p, double scale) {
  const cos30 = 0.8660254037844386;
  const sin30 = 0.5;
  final sx = (p.x - p.z) * cos30;
  final sy = p.y - (p.x + p.z) * sin30;
  return Offset(sx * scale, -sy * scale);
}
