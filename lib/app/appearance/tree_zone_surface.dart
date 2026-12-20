import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../core/domain/inventory_models.dart';
import '../tree/tree_hierarchy.dart';
import 'chromatic_harmony.dart';

/// One hierarchical surface covering a contiguous visible branch segment.
@immutable
class TreeZoneSpan {
  const TreeZoneSpan({
    required this.nodeId,
    required this.zone,
    required this.startIndex,
    required this.endIndex,
    required this.nestLevel,
    required this.depth,
  });

  final String nodeId;
  final SurfaceZone zone;
  final int startIndex;
  final int endIndex;
  final int nestLevel;
  final int depth;

  bool containsIndex(int index) => index >= startIndex && index <= endIndex;
}

/// Shared geometry for zone paints and viewport light (must match tree chrome).
abstract final class TreeZoneGeometry {
  static const rowHorizontalPad = 4.0;
  static const edgePeek = AppearanceDefaults.surfaceInsetPerNest;

  /// Territory left edge: the branch axis of the group's head row, in the
  /// same row coordinates as [TreeHierarchyGutter] (pad + indicator slot).
  static double leftForDepth(int depth) =>
      rowHorizontalPad +
      TreeUnconsultedIndicator.slotWidth +
      TreeHierarchy.branchAxisXForDepth(depth);

  /// X where the viewport light layer reaches full opacity.
  ///
  /// [compositionWidth] is the **work viewport** width (not tree content).
  /// [trailingContentInset] accounts for scroll padding on the trailing edge.
  static double lightFullX({
    required double compositionWidth,
    required double priceColumnWidth,
    double trailingContentInset = 0,
  }) {
    final byFraction =
        compositionWidth * AppearanceDefaults.lightTransitionFull;
    final byValues = compositionWidth -
        trailingContentInset -
        priceColumnWidth -
        TreeHierarchy.actionColumnWidth;
    final start =
        compositionWidth * AppearanceDefaults.lightTransitionStart;
    return byFraction < byValues
        ? byFraction.clamp(start, compositionWidth)
        : byValues.clamp(start, compositionWidth);
  }
}

/// One flattened row contribution for [TreeZoneLayout.computeEntries].
@immutable
class TreeZoneLayoutEntry {
  const TreeZoneLayoutEntry({
    required this.zoneNode,
    required this.depth,
    this.nestBoost = 0,
  });

  /// Territory node for this row; null for leaves / inline editors without zone.
  final InventoryNode? zoneNode;
  final int depth;

  /// Extra nest levels for condensed ancestors (Actions path rows, V4-UX-04).
  ///
  /// Condensing structural parents into a `_PathSlot` removes their spans from
  /// the flat list; without a boost the deepest node would get `nestLevel == 0`
  /// and be skipped by the chromatic painter (outer shell is never painted).
  final int nestBoost;
}

/// Builds nested zone spans from a flattened visible tree.
abstract final class TreeZoneLayout {
  static List<TreeZoneSpan> compute({
    required List<({InventoryNode node, int depth})> entries,
    required ChromaticRole Function(InventoryNode node) roleFor,
  }) =>
      computeEntries(
        entries: [
          for (final e in entries)
            TreeZoneLayoutEntry(zoneNode: e.node, depth: e.depth),
        ],
        roleFor: roleFor,
      );

  /// Shared span builder for Biens-style rows and Actions condensed slots.
  static List<TreeZoneSpan> computeEntries({
    required List<TreeZoneLayoutEntry> entries,
    required ChromaticRole Function(InventoryNode node) roleFor,
  }) {
    final spans = <TreeZoneSpan>[];
    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final zoneNode = entry.zoneNode;
      if (zoneNode == null) continue;
      final zone = surfaceZoneForRole(roleFor(zoneNode));
      if (zone == null) continue;
      var end = i;
      for (var j = i + 1; j < entries.length; j++) {
        if (entries[j].depth <= entry.depth) break;
        end = j;
      }
      var nest = entry.nestBoost;
      for (final existing in spans) {
        if (existing.startIndex <= i && existing.endIndex >= end) {
          nest++;
        }
      }
      spans.add(
        TreeZoneSpan(
          nodeId: zoneNode.id,
          zone: zone,
          startIndex: i,
          endIndex: end,
          nestLevel: nest,
          depth: entry.depth,
        ),
      );
    }
    return spans;
  }
}

/// Full work-surface composition (SVG order, V4-UX-02-C2).
///
/// Paint order on the **viewport**:
/// 1. Master fill
/// 2. Territories composed opaquely, then restored at 60 % group opacity
/// 3. Global horizontal light
/// 4. Child (functional tree chrome)
///
/// Territories follow scroll/content geometry; master + light stay viewport-bound.
class ChromaticMasterFill extends StatelessWidget {
  const ChromaticMasterFill({
    super.key,
    required this.master,
    required this.light,
    required this.priceColumnWidth,
    required this.child,
    this.trailingContentInset = 0,
  });

  final Color master;
  final Color light;
  final double priceColumnWidth;
  final double trailingContentInset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final lightFullX = TreeZoneGeometry.lightFullX(
          compositionWidth: width,
          priceColumnWidth: priceColumnWidth,
          trailingContentInset: trailingContentInset,
        );
        return _ChromaticWorkSurface(
          master: master,
          light: light,
          compositionWidth: width,
          lightFullX: lightFullX,
          child: _ScrollCompositionRepaint(
            child: child,
          ),
        );
      },
    );
  }
}

/// Marks the viewport composition dirty when the tree scrolls.
class _ScrollCompositionRepaint extends StatelessWidget {
  const _ScrollCompositionRepaint({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (_) {
        final render = context
            .findAncestorRenderObjectOfType<_RenderChromaticWorkSurface>();
        render?.markNeedsPaint();
        return false;
      },
      child: child,
    );
  }
}

class _ChromaticWorkSurface extends SingleChildRenderObjectWidget {
  const _ChromaticWorkSurface({
    required this.master,
    required this.light,
    required this.compositionWidth,
    required this.lightFullX,
    required Widget child,
  }) : super(child: child);

  final Color master;
  final Color light;
  final double compositionWidth;
  final double lightFullX;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderChromaticWorkSurface(
      master: master,
      light: light,
      compositionWidth: compositionWidth,
      lightFullX: lightFullX,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderChromaticWorkSurface renderObject,
  ) {
    renderObject
      ..master = master
      ..light = light
      ..compositionWidth = compositionWidth
      ..lightFullX = lightFullX;
  }
}

/// Viewport painter: master → territories@60% → light → child (SVG order).
class _RenderChromaticWorkSurface extends RenderProxyBox {
  _RenderChromaticWorkSurface({
    required Color master,
    required Color light,
    required double compositionWidth,
    required double lightFullX,
  }) : _master = master,
       _light = light,
       _compositionWidth = compositionWidth,
       _lightFullX = lightFullX;

  Color _master;
  Color _light;
  double _compositionWidth;
  double _lightFullX;

  set master(Color value) {
    if (_master == value) return;
    _master = value;
    markNeedsPaint();
  }

  set light(Color value) {
    if (_light == value) return;
    _light = value;
    markNeedsPaint();
  }

  set compositionWidth(double value) {
    if (_compositionWidth == value) return;
    _compositionWidth = value;
    markNeedsPaint();
  }

  set lightFullX(double value) {
    if (_lightFullX == value) return;
    _lightFullX = value;
    markNeedsPaint();
  }

  @override
  bool get isRepaintBoundary => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    final bounds = offset & size;

    // 1. Fond maître — viewport complet.
    canvas.drawRect(bounds, Paint()..color = _master);

    // 2–3. Groupe territoires composés, opacité globale 60 % (saveLayer).
    final densityPaint = Paint()
      ..color = Color.fromRGBO(255, 255, 255, AppearanceDefaults.matterDensity);
    canvas.saveLayer(bounds, densityPaint);

    final registry = _findTerritoryRegistry(child);
    if (registry != null) {
      final territories = <({TreeZoneSpan span, Rect rect})>[];
      registry.collectTerritories(territories);
      territories.sort((a, b) => a.span.nestLevel.compareTo(b.span.nestLevel));
      for (final entry in territories) {
        if (entry.span.nestLevel == 0) continue;
        final rect = _mapDescendantRect(registry, entry.rect).shift(offset);
        registry.paintTerritory(canvas, entry.span, rect);
      }
    }

    canvas.restore();

    // 4. Lumière globale unique — après les territoires, viewport complet.
    _paintViewportLight(canvas, bounds);

    // 5. Éléments fonctionnels.
    if (child != null) {
      context.paintChild(child!, offset);
    }
  }

  void _paintViewportLight(Canvas canvas, Rect bounds) {
    final w = _compositionWidth <= 0 ? bounds.width : _compositionWidth;
    final start =
        (AppearanceDefaults.lightTransitionStart * w).clamp(0.0, w);
    final full = _lightFullX.clamp(start, w);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          _light.withValues(alpha: 0),
          _light.withValues(alpha: 0),
          _light.withValues(alpha: 1),
          _light.withValues(alpha: 1),
        ],
        stops: [
          0.0,
          (start / w).clamp(0.0, 1.0),
          (full / w).clamp(0.0, 1.0),
          1.0,
        ],
      ).createShader(bounds);
    canvas.drawRect(bounds, paint);
  }

  _RenderChromaticTerritories? _findTerritoryRegistry(RenderObject? node) {
    if (node == null) return null;
    if (node is _RenderChromaticTerritories) return node;
    _RenderChromaticTerritories? found;
    node.visitChildren((child) {
      found ??= _findTerritoryRegistry(child);
    });
    return found;
  }

  /// Maps a rect in [registry] local coords into this render object's local space.
  Rect _mapDescendantRect(_RenderChromaticTerritories registry, Rect local) {
    final transform = registry.getTransformTo(this);
    return MatrixUtils.transformRect(transform, local);
  }
}

/// Local hierarchical territory markers + row content (no master/light paint).
///
/// Territory geometry is painted by [_RenderChromaticWorkSurface] so the global
/// light layer can sit between territories and functional chrome.
class TreeZoneSurfaceBody extends StatelessWidget {
  const TreeZoneSurfaceBody({
    super.key,
    required this.rowCount,
    required this.spans,
    required this.colors,
    required this.rowBuilder,
    required this.priceColumnWidth,
  });

  final int rowCount;
  final List<TreeZoneSpan> spans;
  final ResolvedAppearanceColors colors;
  final Widget Function(int index) rowBuilder;
  final double priceColumnWidth;

  @override
  Widget build(BuildContext context) {
    if (rowCount <= 0) return const SizedBox.shrink();
    return _ChromaticTerritoryHost(
      spans: spans,
      colors: colors,
      child: _buildContentTree(),
    );
  }

  Widget _buildContentTree() {
    final roots = [
      for (final span in spans)
        if (span.nestLevel == 0) span,
    ]..sort((a, b) => a.startIndex.compareTo(b.startIndex));

    if (roots.isEmpty) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (var i = 0; i < rowCount; i++) rowBuilder(i)],
      );
    }

    final children = <Widget>[];
    var i = 0;
    var rootAt = 0;
    while (i < rowCount) {
      if (rootAt < roots.length && roots[rootAt].startIndex == i) {
        final root = roots[rootAt++];
        children.add(_buildSpanContent(root));
        i = root.endIndex + 1;
      } else {
        children.add(rowBuilder(i));
        i++;
      }
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  Widget _buildSpanContent(TreeZoneSpan span) {
    final childSpans = [
      for (final s in spans)
        if (s.nestLevel == span.nestLevel + 1 &&
            s.startIndex >= span.startIndex &&
            s.endIndex <= span.endIndex)
          s,
    ]..sort((a, b) => a.startIndex.compareTo(b.startIndex));

    final columnChildren = <Widget>[];
    var i = span.startIndex;
    var childAt = 0;
    while (i <= span.endIndex) {
      if (childAt < childSpans.length && childSpans[childAt].startIndex == i) {
        final child = childSpans[childAt++];
        columnChildren.add(_buildSpanContent(child));
        i = child.endIndex + 1;
      } else {
        columnChildren.add(rowBuilder(i));
        i++;
      }
    }

    return _TerritoryScope(
      span: span,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: columnChildren,
      ),
    );
  }
}

class _TerritoryScope extends SingleChildRenderObjectWidget {
  const _TerritoryScope({required this.span, required super.child});

  final TreeZoneSpan span;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTerritoryScope(span);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderTerritoryScope renderObject,
  ) {
    renderObject.span = span;
  }
}

class _RenderTerritoryScope extends RenderProxyBox {
  _RenderTerritoryScope(this._span);
  TreeZoneSpan _span;

  TreeZoneSpan get span => _span;

  set span(TreeZoneSpan value) {
    if (identical(_span, value)) return;
    _span = value;
    markNeedsPaint();
    _notifyWorkSurface();
  }

  @override
  void performLayout() {
    super.performLayout();
    _notifyWorkSurface();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    // Geometry only — surfaces are painted by the viewport work surface.
    super.paint(context, offset);
  }

  void _notifyWorkSurface() {
    RenderObject? node = parent;
    while (node != null) {
      if (node is _RenderChromaticWorkSurface) {
        node.markNeedsPaint();
        return;
      }
      node = node.parent;
    }
  }
}

class _ChromaticTerritoryHost extends SingleChildRenderObjectWidget {
  const _ChromaticTerritoryHost({
    required this.spans,
    required this.colors,
    required Widget child,
  }) : super(child: child);

  final List<TreeZoneSpan> spans;
  final ResolvedAppearanceColors colors;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderChromaticTerritories(spans: spans, colors: colors);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderChromaticTerritories renderObject,
  ) {
    renderObject
      ..spans = spans
      ..colors = colors;
  }
}

/// Territory registry + geometry painter (invoked from the viewport surface).
class _RenderChromaticTerritories extends RenderProxyBox {
  _RenderChromaticTerritories({
    required List<TreeZoneSpan> spans,
    required ResolvedAppearanceColors colors,
  }) : _spans = spans,
       _colors = colors;

  List<TreeZoneSpan> _spans;
  ResolvedAppearanceColors _colors;

  set spans(List<TreeZoneSpan> value) {
    if (identical(_spans, value)) return;
    _spans = value;
    markNeedsPaint();
    _notifyWorkSurface();
  }

  set colors(ResolvedAppearanceColors value) {
    if (identical(_colors, value)) return;
    _colors = value;
    markNeedsPaint();
    _notifyWorkSurface();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    // Rows only — territories + light are painted by [_RenderChromaticWorkSurface].
    super.paint(context, offset);
  }

  void collectTerritories(List<({TreeZoneSpan span, Rect rect})> out) {
    _collectTerritories(child, out);
  }

  void _collectTerritories(
    RenderObject? node,
    List<({TreeZoneSpan span, Rect rect})> out,
  ) {
    if (node == null) return;
    if (node is _RenderTerritoryScope) {
      final local = MatrixUtils.transformPoint(
        node.getTransformTo(this),
        Offset.zero,
      );
      out.add((span: node.span, rect: local & node.size));
    }
    node.visitChildren((child) {
      _collectTerritories(child, out);
    });
  }

  Color _parentColorFor(TreeZoneSpan span) {
    TreeZoneSpan? parent;
    for (final s in _spans) {
      if (s.nestLevel == span.nestLevel - 1 &&
          s.startIndex <= span.startIndex &&
          s.endIndex >= span.endIndex) {
        parent = s;
        break;
      }
    }
    if (parent == null || parent.nestLevel == 0) {
      return _colors.surface(SurfaceZone.master);
    }
    return _colors.surface(parent.zone);
  }

  void paintTerritory(Canvas canvas, TreeZoneSpan span, Rect bounds) {
    final left = TreeZoneGeometry.leftForDepth(span.depth);
    final right = bounds.width - TreeZoneGeometry.edgePeek;
    final bottom = bounds.height - TreeZoneGeometry.edgePeek;
    if (right <= left || bottom <= 0) return;

    final rect = Rect.fromLTRB(
      bounds.left + left,
      bounds.top,
      bounds.left + right,
      bounds.top + bottom,
    );
    if (rect.width <= 0 || rect.height <= 0) return;

    final rrect = RRect.fromRectAndRadius(
      rect,
      const Radius.circular(AppearanceDefaults.surfaceCornerRadius),
    );

    final parentColor = _parentColorFor(span);
    final ownColor = _colors.surface(span.zone);
    final fusion = AppearanceDefaults.topFusionHeight.clamp(0.02, 0.5);

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [parentColor, ownColor, ownColor],
        stops: [0.0, fusion, 1.0],
      ).createShader(rect);

    canvas.drawRRect(rrect, paint);
  }

  void _notifyWorkSurface() {
    RenderObject? node = parent;
    while (node != null) {
      if (node is _RenderChromaticWorkSurface) {
        node.markNeedsPaint();
        return;
      }
      node = node.parent;
    }
  }
}
