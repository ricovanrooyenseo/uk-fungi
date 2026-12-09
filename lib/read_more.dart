import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'models.dart';
import 'widgets.dart';

/// One outside page about a species.
class ReadMoreLink {
  const ReadMoreLink(this.label, this.detail, this.icon, this.uri);

  final String label;
  final String detail;
  final IconData icon;
  final Uri uri;
}

/// Links are built from the scientific name, so they work for every species
/// without storing anything. Wikipedia jumps straight to the article when the
/// name matches, otherwise it shows its search results.
List<ReadMoreLink> readMoreLinks(Species s) {
  final name = s.scientific;
  return [
    ReadMoreLink(
      'Wikipedia',
      'Description, history and names',
      Icons.menu_book_rounded,
      Uri.https('en.wikipedia.org', '/w/index.php',
          {'title': 'Special:Search', 'search': name, 'go': 'Go'}),
    ),
    ReadMoreLink(
      'GBIF',
      'Taxonomy and where it has been recorded',
      Icons.public_rounded,
      Uri.https('www.gbif.org', '/species/search', {'q': name}),
    ),
    ReadMoreLink(
      'iNaturalist',
      'Photos from other people\'s finds',
      Icons.photo_library_outlined,
      Uri.https('www.inaturalist.org', '/search', {'q': name}),
    ),
  ];
}

Future<void> openLink(BuildContext context, Uri uri) async {
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (opened || !context.mounted) return;
  await Clipboard.setData(ClipboardData(text: uri.toString()));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Could not open it here. The link is copied.')),
  );
}

/// "Read more" block for the species page.
class ReadMoreSection extends StatelessWidget {
  const ReadMoreSection(this.species, {super.key});

  final Species species;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final links = readMoreLinks(species);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Overline('Read more'),
        const SizedBox(height: 6),
        for (final l in links)
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => openLink(context, l.uri),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                child: Row(
                  children: [
                    Icon(l.icon, size: 20, color: scheme.primary),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.label, style: text.titleSmall),
                          Text(
                            l.detail,
                            style: text.bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.open_in_new_rounded,
                        size: 18, color: scheme.onSurfaceVariant),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Text(
          'Opens in your browser, so it needs a connection. These pages are '
          'not part of this app, and some say a species is edible. Never eat '
          'anything on the strength of a web page.',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
