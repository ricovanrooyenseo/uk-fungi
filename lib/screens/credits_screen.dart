import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../map/map_real.dart';
import '../models.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets.dart';

/// Where the pictures and map data come from, and under what licence.
class CreditsScreen extends ConsumerWidget {
  const CreditsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final async = ref.watch(speciesProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Text('Credits',
            style: serif(TextStyle(color: scheme.primary, fontSize: 20))),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text('Could not load the species list.\n$e')),
        data: (all) {
          final entries = <_PhotoEntry>[
            for (final s in all)
              for (final p in s.photos) _PhotoEntry(s, p),
          ]..sort((a, b) => a.species.common.compareTo(b.species.common));

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const Overline('Map data'),
                    const SizedBox(height: 8),
                    ..._mapCredits(context),
                    const SizedBox(height: 24),
                    Overline('Photos (${entries.length})'),
                    const SizedBox(height: 8),
                    Text(
                      entries.isEmpty
                          ? 'No photos have been added yet.'
                          : 'Each photo belongs to its photographer and is '
                              'used under the licence shown. Tap a line to '
                              'copy the link to the original.',
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ]),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList.separated(
                  itemCount: entries.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, color: scheme.outlineVariant),
                  itemBuilder: (context, i) => _PhotoCreditRow(entries[i]),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const Overline('About the information'),
                    const SizedBox(height: 8),
                    Text(
                      'Species names, seasons, habitats and notes are a draft '
                      'and have not been reviewed by an expert. Hazard labels '
                      'are a warning only. There is no photo identification '
                      'and no edible or safe label, on purpose.\n\n'
                      'Many seasons are worked out from the months in which '
                      'people recorded each species in the UK, using '
                      'occurrence records from GBIF (gbif.org). That shows '
                      'when a species gets recorded, not exactly when it '
                      'fruits, so treat it as a rough guide.',
                      style: text.bodyMedium?.copyWith(height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    const DisclaimerLine(),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _mapCredits(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    Widget item(String title, String body) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(body,
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  )),
            ],
          ),
        );
    if (!kHasRealMap) {
      return [
        item('Hand-drawn map',
            'The map is drawn by hand for this app. It is a rough guide, not '
            'a survey.'),
      ];
    }
    return [
      item('Coastlines, rivers, lakes and towns',
          'Natural Earth (naturalearthdata.com). Public domain.'),
      item('Terrain',
          'Terrain Tiles on AWS, built from Mapzen and Tilezen data, with '
          'SRTM and other public elevation sources.'),
      item('Land cover',
          'ESA WorldCover 2021. © ESA WorldCover project / Contains modified '
          'Copernicus Sentinel data (2021) processed by ESA WorldCover '
          'consortium. CC BY 4.0. (If the map was built from Corine Land '
          'Cover 2018 instead: © European Union, Copernicus Land Monitoring '
          'Service 2018, European Environment Agency.)'),
      item('Drawing',
          'The pixel-art map is drawn from these sources by this app. It is '
          'simplified and is not accurate enough to navigate by.'),
    ];
  }
}

class _PhotoEntry {
  const _PhotoEntry(this.species, this.photo);
  final Species species;
  final PhotoInfo photo;
}

class _PhotoCreditRow extends StatelessWidget {
  const _PhotoCreditRow(this.e);

  final _PhotoEntry e;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final p = e.photo;
    final who = p.credit.isEmpty ? 'Unknown photographer' : p.credit;
    final lic = p.licence.isEmpty ? 'licence not recorded' : p.licence;
    return InkWell(
      onTap: p.source.isEmpty
          ? null
          : () {
              Clipboard.setData(ClipboardData(text: p.source));
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: Text('Link copied'),
                    duration: Duration(seconds: 2),
                  ),
                );
            },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    e.species.common,
                    style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '$who · $lic',
                    style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (p.source.isNotEmpty)
              Icon(Icons.copy_rounded, size: 16, color: scheme.outline),
          ],
        ),
      ),
    );
  }
}
