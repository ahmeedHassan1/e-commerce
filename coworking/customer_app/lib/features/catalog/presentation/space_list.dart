import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import 'space_card.dart';
import 'spaces_cubit.dart';

class SpaceList extends StatelessWidget {
  const SpaceList({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<SpacesCubit, SpacesState>(
        builder: (context, s) {
          if (s.loading) return const Center(child: CircularProgressIndicator());
          if (s.error != null) return _Message(Icons.cloud_off_outlined, s.error!);
          final spaces = s.visible;
          if (spaces.isEmpty) {
            return _Message(
              Icons.search_off,
              s.query.trim().isEmpty ? 'No spaces here yet. Check back soon.' : 'No spaces match "${s.query.trim()}".',
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [for (final sp in spaces) SpaceCard(sp)],
          );
        },
      );
}

class _Message extends StatelessWidget {
  const _Message(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 40, color: muted),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(color: muted)),
          ]),
        ),
      );
}
