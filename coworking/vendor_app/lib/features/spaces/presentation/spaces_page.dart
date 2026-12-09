import 'package:coworking_shared/coworking_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base64_image.dart';
import '../../../core/confirm.dart';
import '../../../core/theme.dart';
import '../../bookings/presentation/bookings_page.dart';
import 'add_space_page.dart';
import 'spaces_cubit.dart';

class SpacesPage extends StatelessWidget {
  const SpacesPage({super.key, required this.category});

  final WorkspaceCategory category;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => GetIt.I<SpacesCubit>(param1: category.id),
        child: Scaffold(
          appBar: AppBar(title: Text(category.name, style: Theme.of(context).textTheme.headlineSmall), toolbarHeight: 72),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => AddSpacePage(category: category)),
            ),
            icon: const Icon(Icons.add_business),
            label: const Text('Add space'),
          ),
          body: BlocConsumer<SpacesCubit, SpacesState>(
            listenWhen: (_, s) => s.error != null,
            listener: (context, s) =>
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.error!))),
            builder: (context, s) {
              if (s.loading) return const Center(child: CircularProgressIndicator());
              if (s.spaces.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('No spaces here yet. Tap Add space to list the first one.', textAlign: TextAlign.center, style: TextStyle(color: muted))));
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                children: [for (final space in s.spaces) _SpaceCard(space)],
              );
            },
          ),
        ),
      );
}

class _SpaceCard extends StatelessWidget {
  const _SpaceCard(this.space);

  final Space space;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => BookingsPage(space: space)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(borderRadius: BorderRadius.circular(24), child: Base64Image(space.imageBase64, height: 170)),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 0, 0),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(space.name, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text('${space.roomCount} rooms · ${space.seatsPerRoom} seats each', style: Theme.of(context).textTheme.bodySmall),
                    Text(space.locationLabel, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    const Row(children: [
                      Icon(Icons.event_note_outlined, size: 16, color: brand),
                      SizedBox(width: 4),
                      Text('View bookings', style: TextStyle(color: brand, fontWeight: FontWeight.w600, fontSize: 13)),
                    ]),
                  ]),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Delete ${space.name}',
                  onPressed: () async {
                    final cubit = context.read<SpacesCubit>();
                    if (await confirmDelete(
                      context,
                      title: 'Delete ${space.name}?',
                      message: 'This also deletes all of its bookings and cannot be undone.',
                    )) {
                      cubit.remove(space.id);
                    }
                  },
                ),
              ]),
            ),
          ]),
        ),
      );
}
