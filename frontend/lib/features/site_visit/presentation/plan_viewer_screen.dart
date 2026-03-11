import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/pin_model.dart';
import '../providers/pin_provider.dart';
import 'widgets/pin_form_bottom_sheet.dart';

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

class PlanViewerScreen extends ConsumerStatefulWidget {
  final String planImageUrl;
  final String siteVisitId;

  const PlanViewerScreen({
    super.key,
    this.planImageUrl = '',
    required this.siteVisitId,
  });

  @override
  ConsumerState<PlanViewerScreen> createState() => _PlanViewerScreenState();
}

class _PlanViewerScreenState extends ConsumerState<PlanViewerScreen> {
  // ---- Image measurement ---------------------------------------------------

  final GlobalKey _imageKey = GlobalKey();

  // ---- Tap debug -----------------------------------------------------------

  double? _lastNormX;
  double? _lastNormY;

  // ---- Rotation editor state -----------------------------------------------
  //
  // _editingPin  — which pin is currently being rotated (null = none)
  // _angleNotifier — current slider angle in DEGREES.
  //
  // The notifier is updated directly (no setState) during slider drag so only
  // the ValueListenableBuilder subtrees rebuild — giving smooth 60 fps without
  // flooding the widget tree.

  PinModel? _editingPin;
  final ValueNotifier<double> _angleNotifier = ValueNotifier<double>(0.0);

  // -------------------------------------------------------------------------
  // Lifecycle
  // -------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(pinProvider.notifier).fetchPins(widget.siteVisitId);
    });
  }

  @override
  void dispose() {
    _angleNotifier.dispose();
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // Coordinate math
  // -------------------------------------------------------------------------

  Size? get _imageSize {
    final box = _imageKey.currentContext?.findRenderObject() as RenderBox?;
    return (box?.hasSize == true) ? box!.size : null;
  }

  void _onTapDown(TapDownDetails details) {
    final size = _imageSize;
    if (size == null || size.isEmpty) return;

    // If the rotation panel is open, tapping the image closes it.
    if (_editingPin != null) {
      setState(() => _editingPin = null);
      return;
    }

    final normX = (details.localPosition.dx / size.width).clamp(0.0, 1.0);
    final normY = (details.localPosition.dy / size.height).clamp(0.0, 1.0);

    setState(() {
      _lastNormX = normX;
      _lastNormY = normY;
    });

    showPinFormBottomSheet(
      context: context,
      normalizedX: normX,
      normalizedY: normY,
      siteVisitId: widget.siteVisitId,
    );
  }

  // -------------------------------------------------------------------------
  // Rotation editor callbacks
  // -------------------------------------------------------------------------

  void _onPinLongPress(PinModel pin) {
    // Open the rotation panel for this pin.
    setState(() => _editingPin = pin);
    _angleNotifier.value = pin.angle; // already in degrees
  }

  void _closeRotationEditor() {
    setState(() => _editingPin = null);
  }

  /// Called on every slider tick — updates the notifier only (no setState).
  void _onAngleChanged(double deg) {
    _angleNotifier.value = deg;
  }

  /// Called when the user lifts the slider thumb — persist to backend.
  Future<void> _onAngleCommitted(double deg) async {
    final pin = _editingPin;
    if (pin == null) return;
    await ref.read(pinProvider.notifier).updatePin(pin.id, angle: deg);
    // Provider replaces the pin in state; the rotation editor stays open so
    // the user can keep fine-tuning without any visual jump.
  }

  // -------------------------------------------------------------------------
  // Pin widget
  // -------------------------------------------------------------------------

  static const double _pinSize = 32.0;

  Widget _buildPin(PinModel pin, int index, Size imageSize) {
    final px = pin.x * imageSize.width;
    final py = pin.y * imageSize.height;
    final isEditing = _editingPin?.id == pin.id;

    return Positioned(
      left: px - _pinSize / 2,
      top: py - _pinSize / 2,
      child: GestureDetector(
        // Long press opens the rotation panel; absorb the event so the outer
        // GestureDetector (for placing new pins) does not fire.
        onLongPress: () => _onPinLongPress(pin),
        child: isEditing
            // ── Editing: angle driven by ValueNotifier (no setState during drag)
            ? ValueListenableBuilder<double>(
                valueListenable: _angleNotifier,
                builder: (_, deg, child) => Transform.rotate(
                  angle: deg * (math.pi / 180.0),
                  child: child,
                ),
                child: _PinCircle(
                  index: index,
                  status: pin.status,
                  isSelected: true,
                ),
              )
            // ── Normal: angle from provider state (degrees → radians)
            : Transform.rotate(
                angle: pin.angle * (math.pi / 180.0),
                child: _PinCircle(
                  index: index,
                  status: pin.status,
                  isSelected: false,
                ),
              ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Rotation editor panel
  // -------------------------------------------------------------------------

  Widget _buildRotationPanel() {
    final pin = _editingPin!;
    final theme = Theme.of(context);

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Material(
        color: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHigh,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(16)),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 12,
                offset: Offset(0, -4),
              ),
            ],
          ),
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 12,
            bottom: MediaQuery.of(context).padding.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header row
              Row(
                children: [
                  const Icon(Icons.rotate_90_degrees_ccw_outlined, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      pin.title,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Live degree readout — only this Text rebuilds during drag
                  ValueListenableBuilder<double>(
                    valueListenable: _angleNotifier,
                    builder: (_, deg, __) => Text(
                      '${deg.round()}°',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    tooltip: 'Close',
                    onPressed: _closeRotationEditor,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),

              // Slider — ValueListenableBuilder rebuilds only this subtree
              ValueListenableBuilder<double>(
                valueListenable: _angleNotifier,
                builder: (_, deg, __) => Slider(
                  value: deg,
                  min: 0,
                  max: 360,
                  divisions: 360,
                  onChanged: _onAngleChanged,
                  onChangeEnd: _onAngleCommitted,
                ),
              ),

              // Quick-angle chips
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [0, 45, 90, 135, 180, 225, 270, 315].map((deg) {
                  return InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () {
                      _onAngleChanged(deg.toDouble());
                      _onAngleCommitted(deg.toDouble());
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      child: Text(
                        '$deg°',
                        style: theme.textTheme.labelSmall
                            ?.copyWith(color: theme.colorScheme.outline),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Debug overlay
  // -------------------------------------------------------------------------

  Widget _buildDebugOverlay(int pinCount) {
    final coordText = (_lastNormX != null && _lastNormY != null)
        ? 'x: ${_lastNormX!.toStringAsFixed(4)}  '
            'y: ${_lastNormY!.toStringAsFixed(4)}'
        : 'Tap to place · Long-press to rotate';

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        color: Colors.black.withValues(alpha: 0.55),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: SafeArea(
          bottom: false,
          child: Row(
            children: [
              const Icon(Icons.my_location, color: Colors.white70, size: 14),
              const SizedBox(width: 6),
              Text(
                coordText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontFamily: 'monospace',
                ),
              ),
              const Spacer(),
              Text(
                '$pinCount pin${pinCount == 1 ? '' : 's'}',
                style:
                    const TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Build
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final pinState = ref.watch(pinProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Plan Viewer'),
        actions: [
          if (pinState.isLoading)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white54),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh pins',
            onPressed: () =>
                ref.read(pinProvider.notifier).fetchPins(widget.siteVisitId),
          ),
        ],
      ),
      body: Stack(
        children: [
          // ── Zoomable canvas ───────────────────────────────────────────────
          InteractiveViewer(
            minScale: 0.5,
            maxScale: 8.0,
            boundaryMargin: const EdgeInsets.all(double.infinity),
            child: GestureDetector(
              onTapDown: _onTapDown,
              child: _PlanImageWithPins(
                planImageUrl: widget.planImageUrl,
                imageKey: _imageKey,
                pins: pinState.pins,
                buildPin: _buildPin,
              ),
            ),
          ),

          // ── Info overlay ──────────────────────────────────────────────────
          _buildDebugOverlay(pinState.pins.length),

          // ── Rotation editor panel ─────────────────────────────────────────
          if (_editingPin != null) _buildRotationPanel(),

          // ── Error banner ──────────────────────────────────────────────────
          if (pinState.error != null && pinState.pins.isEmpty)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Material(
                borderRadius: BorderRadius.circular(12),
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline,
                          color: Theme.of(context)
                              .colorScheme
                              .onErrorContainer),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          pinState.error!,
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onErrorContainer,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => ref
                            .read(pinProvider.notifier)
                            .fetchPins(widget.siteVisitId),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Stateless pin circle — extracted so const constructors reduce allocations
// ---------------------------------------------------------------------------

class _PinCircle extends StatelessWidget {
  final int index;
  final String status;
  final bool isSelected;

  const _PinCircle({
    required this.index,
    required this.status,
    required this.isSelected,
  });

  Color get _color {
    switch (status) {
      case 'Resolved':
        return Colors.green.shade600;
      case 'InProgress':
        return Colors.orange.shade700;
      default:
        return Colors.red.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: _color,
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? Colors.white : Colors.white70,
          width: isSelected ? 2.5 : 1.5,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: _color.withValues(alpha: 0.6),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
                const BoxShadow(
                  color: Colors.black38,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ]
            : const [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      alignment: Alignment.center,
      child: Text(
        '${index + 1}',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          height: 1,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Plan image + pin overlay (stable StatelessWidget — GlobalKey never changes)
// ---------------------------------------------------------------------------

class _PlanImageWithPins extends StatelessWidget {
  final String planImageUrl;
  final GlobalKey imageKey;
  final List<PinModel> pins;
  final Widget Function(PinModel, int, Size) buildPin;

  const _PlanImageWithPins({
    required this.planImageUrl,
    required this.imageKey,
    required this.pins,
    required this.buildPin,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            // Plan image
            Image.network(
              planImageUrl,
              key: imageKey,
              fit: BoxFit.contain,
              width: constraints.maxWidth,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return SizedBox(
                  width: constraints.maxWidth,
                  height: constraints.maxHeight.isInfinite
                      ? 300
                      : constraints.maxHeight,
                  child: Center(
                    child: CircularProgressIndicator(
                      value: progress.expectedTotalBytes != null
                          ? progress.cumulativeBytesLoaded /
                              progress.expectedTotalBytes!
                          : null,
                      color: Colors.white,
                    ),
                  ),
                );
              },
              errorBuilder: (_, __, ___) => Container(
                width: constraints.maxWidth,
                height: 300,
                color: Colors.grey[900],
                alignment: Alignment.center,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.broken_image, color: Colors.white38, size: 48),
                    SizedBox(height: 8),
                    Text(
                      'Failed to load plan image',
                      style: TextStyle(color: Colors.white38),
                    ),
                  ],
                ),
              ),
            ),

            // Pin overlay
            if (pins.isNotEmpty)
              Positioned.fill(
                child: Builder(
                  builder: (context) {
                    final box = imageKey.currentContext
                        ?.findRenderObject() as RenderBox?;
                    final size =
                        (box?.hasSize == true) ? box!.size : null;
                    if (size == null || size.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return Stack(
                      children: [
                        for (int i = 0; i < pins.length; i++)
                          buildPin(pins[i], i, size),
                      ],
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
