import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../map/detail_painter.dart';
import '../map/map_labels.dart';
import '../map/map_painters.dart';
import '../map/uk_map.dart';
import '../models.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets.dart';

/// A drawn pixel map of Britain. Your pinned finds sit on it, joined by a
/// trail in the order you found them. Pins are placed by tapping the map.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key, required this.species});

  final List<Species> species;

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final TransformationController _controller = TransformationController();
  String? _selectedId;
  String? _placingId;
  bool _fog = true;

  /// Current zoom, so pins and the trail can shrink as you zoom in.
  final ValueNotifier<double> _zoom = ValueNotifier<double>(1);

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTransform);
  }

  void _onTransform() {
    final s = _controller.value.getMaxScaleOnAxis();
    if ((s - _zoom.value).abs() > 0.02) _zoom.value = s;
  }

  @override
  void dispose() {
    _controller.removeListener(_onTransform);
    _controller.dispose();
    _zoom.dispose();
    super.dispose();
  }

  void _snack(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        persist: false,
        duration: const Duration(seconds: 3),
        content: Text(message),
      ),
    );
  }

  String _date(DateTime d) => '${d.day} ${monthNames[d.month - 1]} ${d.year}';

  void _onTap(Offset p, double iw, double ih, List<Find> finds) {
    final mx = p.dx * mapW / iw;
    final my = p.dy * mapH / ih;
    final placing = _placingId;
    if (placing != null) {
      if (!ukMap.isLandAtPixel(mx, my)) {
        _snack('That is sea. Tap on land.');
        return;
      }
      final ll = mapToLonLat(mx, my);
      ref.read(findsProvider.notifier).setPin(placing, ll.lat, ll.lon);
      setState(() {
        _selectedId = placing;
        _placingId = null;
      });
      return;
    }
    // Pins shrink as you zoom, so measure the tap target in screen pixels.
    final scale = _zoom.value;
    final f0 = pinFactor(scale);
    var bestDist = (22 / (iw / mapW * scale)).clamp(4.0, 30.0).toDouble();
    Find? best;
    for (final f in finds) {
      if (!f.hasPin) continue;
      final m = lonLatToMap(f.lon!, f.lat!);
      final d = math.sqrt(
          math.pow(m.x - mx, 2) + math.pow(m.y - 8 * f0 - my, 2));
      if (d < bestDist) {
        bestDist = d;
        best = f;
      }
    }
    setState(() => _selectedId = best?.id);
  }

  Future<void> _choosePin(List<Find> finds, Map<String, Species> byId) async {
    if (finds.isEmpty) {
      _snack('Log a find first, then pin it here.');
      return;
    }
    final unpinned = finds.where((f) => !f.hasPin).take(12).toList();
    if (unpinned.isEmpty) {
      _snack('All your finds already have a pin.');
      return;
    }
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text('Which find?',
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final f in unpinned)
                    ListTile(
                      title: Text(byId[f.speciesId]?.common ?? f.speciesId),
                      subtitle: Text(_date(f.when)),
                      onTap: () => Navigator.of(context).pop(f.id),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (picked != null) {
      setState(() {
        _placingId = picked;
        _selectedId = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final finds = ref.watch(findsProvider).value ?? const <Find>[];
    final byId = {for (final s in widget.species) s.id: s};
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final pinned = finds.where((f) => f.hasPin).toList()
      ..sort((a, b) => a.when.compareTo(b.when));
    final pins = <MapPin>[
      for (final f in pinned)
        MapPin(
          id: f.id,
          x: lonLatToMap(f.lon!, f.lat!).x,
          y: lonLatToMap(f.lon!, f.lat!).y,
          selected: f.id == _selectedId,
        ),
    ];

    Find? selected;
    Find? placing;
    for (final f in finds) {
      if (f.id == _selectedId && f.hasPin) selected = f;
      if (f.id == _placingId) placing = f;
    }

    Widget bottom;
    if (placing != null) {
      final name = byId[placing.speciesId]?.common ?? 'this find';
      bottom = _InfoCard(
        child: Row(
          children: [
            Icon(Icons.touch_app_outlined, color: scheme.primary),
            const SizedBox(width: 10),
            Expanded(child: Text('Tap the map to place $name.')),
            TextButton(
              onPressed: () => setState(() => _placingId = null),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );
    } else if (selected != null) {
      final f = selected;
      final s = byId[f.speciesId];
      // A rough guess at the habitat from the land cover under the pin.
      final pinAt = lonLatToMap(f.lon!, f.lat!);
      final guess = f.habitat.isEmpty ? ukMap.habitatAt(pinAt.x, pinAt.y) : '';
      bottom = _InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(s?.common ?? f.speciesId,
                      style: serif(text.titleLarge)),
                ),
                if (s != null) HazardBadge(s.hazard),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              f.habitat.isEmpty
                  ? _date(f.when)
                  : '${_date(f.when)} · ${f.habitat}',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (guess.isNotEmpty)
              Text(
                'The map guesses this spot is $guess. Check it yourself.',
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              children: [
                if (guess.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => ref
                        .read(findsProvider.notifier)
                        .setHabitat(f.id, guess),
                    icon: const Icon(Icons.park_outlined, size: 18),
                    label: Text('Add habitat: $guess'),
                  ),
                TextButton.icon(
                  onPressed: () => setState(() {
                    _placingId = f.id;
                    _selectedId = null;
                  }),
                  icon: const Icon(Icons.open_with_rounded, size: 18),
                  label: const Text('Move pin'),
                ),
                TextButton.icon(
                  onPressed: () {
                    ref.read(findsProvider.notifier).setPin(f.id, null, null);
                    setState(() => _selectedId = null);
                  },
                  icon: const Icon(Icons.location_off_outlined, size: 18),
                  label: const Text('Remove pin'),
                ),
              ],
            ),
          ],
        ),
      );
    } else {
      bottom = _InfoCard(
        child: Text(
          pins.isEmpty
              ? 'No pins yet. Choose Place a pin to put a find on the map.'
              : 'Tap a pin to see the find. Pinch to zoom. The trail follows '
                  'the order you found things.',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text('Map', style: serif(text.headlineSmall))),
              FilterChip(
                label: const Text('Fog'),
                selected: _fog,
                onSelected: (v) => setState(() => _fog = v),
              ),
              const SizedBox(width: 8),
              FilledButton.tonalIcon(
                onPressed: () => _choosePin(finds, byId),
                icon: const Icon(Icons.push_pin_outlined, size: 18),
                label: const Text('Place a pin'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) {
                const frame = 4.0;
                const aspect = mapW / mapH;
                var iw = c.maxWidth - frame * 2;
                var ih = iw / aspect;
                if (ih > c.maxHeight - frame * 2) {
                  ih = c.maxHeight - frame * 2;
                  iw = ih * aspect;
                }
                if (iw <= 0 || ih <= 0) return const SizedBox.shrink();
                return Center(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: placing != null
                            ? ochreOf(context)
                            : (Theme.of(context).brightness == Brightness.dark
                                ? const Color(0xFF4A5548)
                                : const Color(0xFF2C2A1C)),
                        width: frame,
                      ),
                    ),
                    child: ClipRect(
                      child: SizedBox(
                        width: iw,
                        height: ih,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            InteractiveViewer(
                              transformationController: _controller,
                              minScale: 1,
                              maxScale: 8,
                              child: SizedBox(
                                width: iw,
                                height: ih,
                                child: GestureDetector(
                                  onTapUp: (d) =>
                                      _onTap(d.localPosition, iw, ih, finds),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      const RepaintBoundary(
                                        child: CustomPaint(
                                          painter: UkBasePainter(),
                                        ),
                                      ),
                                      RepaintBoundary(
                                        child: CustomPaint(
                                          painter: UkDetailPainter(
                                              controller: _controller),
                                        ),
                                      ),
                                      CustomPaint(
                                        painter: MapOverlayPainter(
                                          pins: pins,
                                          fog: _fog,
                                          zoom: _zoom,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // Names stay a fixed size and never block taps.
                            IgnorePointer(
                              child: SizedBox(
                                width: iw,
                                height: ih,
                                child: CustomPaint(
                                  painter:
                                      MapLabelsPainter(controller: _controller),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          bottom,
          const SizedBox(height: 6),
          Text(
            'A drawn map, not for navigation. Photograph, do not pick.',
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: child,
    );
  }
}
