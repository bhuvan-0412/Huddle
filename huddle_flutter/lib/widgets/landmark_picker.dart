import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import '../core/material.dart';
import '../core/theme.dart';
import '../providers/places.dart';
import 'common.dart';

/// Opens the landmark list and returns the one chosen.
Future<Area?> pickLandmark(BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute(builder: (_) => const _LandmarkScreen()));

class _LandmarkScreen extends ConsumerStatefulWidget {
  const _LandmarkScreen();

  @override
  ConsumerState<_LandmarkScreen> createState() => _LandmarkScreenState();
}

class _LandmarkScreenState extends ConsumerState<_LandmarkScreen> {
  String _query = '';

  Widget _list(AsyncValue<List<Area>> areas) {
    if (areas.hasError) {
      return StateMessage.error(
        areas.error!,
        () => ref.invalidate(areasProvider),
      );
    }
    if (!areas.hasValue) return const LoadingRows();
    final query = _query.trim().toLowerCase();
    final found = [
      for (final a in areas.value!)
        if ('${a.name} ${a.locality}'.toLowerCase().contains(query)) a,
    ];
    if (found.isEmpty) {
      return const StateMessage(
        title: 'No landmark by that name',
        body: 'Try the neighbourhood, like Kondapur.',
      );
    }
    final text = Theme.of(context).textTheme;
    return ListView(
      children: [
        for (final (i, a) in found.indexed) ...[
          if (i == 0 || found[i - 1].locality != a.locality)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Text(
                a.locality,
                style: text.labelMedium!.copyWith(color: HuddleColors.muted),
              ),
            ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            title: Text(a.name, style: text.titleMedium),
            onTap: () => Navigator.of(context).pop(a),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Choose a landmark')),
    body: PhoneWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
            child: TextField(
              onChanged: (q) => setState(() => _query = q),
              decoration: const InputDecoration(
                hintText: 'Search landmarks',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: _list(ref.watch(areasProvider)),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A large tappable field showing what was picked.
class PickerTile extends StatelessWidget {
  const PickerTile({
    super.key,
    required this.value,
    required this.onTap,
  });

  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        side: BorderSide(color: HuddleColors.edge),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.place_outlined),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value ?? 'Choose a landmark',
                  style: value == null
                      ? text.bodyLarge!.copyWith(color: HuddleColors.muted)
                      : text.titleMedium,
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
