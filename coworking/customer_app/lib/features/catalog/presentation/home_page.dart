import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/presentation/auth_cubit.dart';
import 'categories_cubit.dart';
import 'space_list.dart';
import 'spaces_cubit.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => GetIt.I<CategoriesCubit>()),
          BlocProvider(create: (_) => GetIt.I<SpacesCubit>(param1: null)),
        ],
        child: const _View(),
      );
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 8, 0),
                child: Row(children: [
                  Expanded(child: Text('Find your\nnext room', style: Theme.of(context).textTheme.headlineMedium)),
                  IconButton(
                    icon: const Icon(Icons.logout),
                    tooltip: 'Log out',
                    onPressed: context.read<AuthCubit>().signOut,
                  ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: TextField(
                  decoration: const InputDecoration(hintText: 'Search by name', prefixIcon: Icon(Icons.search)),
                  onChanged: context.read<SpacesCubit>().search,
                ),
              ),
              const _CategoryPills(),
              const SizedBox(height: 12),
              const Expanded(child: SpaceList()),
            ],
          ),
        ),
      );
}

class _CategoryPills extends StatelessWidget {
  const _CategoryPills();

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoriesCubit>().state.categories;
    final selected = context.select((SpacesCubit c) => c.state.categoryId);
    if (categories.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _Pill('All', selected == null, () => context.read<SpacesCubit>().selectCategory(null)),
          for (final c in categories) _Pill(c.name, selected == c.id, () => context.read<SpacesCubit>().selectCategory(c.id)),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.label, this.selected, this.onTap);

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          labelStyle: TextStyle(fontWeight: FontWeight.w600, color: selected ? Colors.white : null),
          onSelected: (_) => onTap(),
        ),
      );
}
