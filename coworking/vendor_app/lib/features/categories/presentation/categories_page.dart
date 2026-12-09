import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/confirm.dart';
import '../../../core/theme.dart';
import '../../spaces/presentation/spaces_page.dart';
import 'categories_cubit.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => GetIt.I<CategoriesCubit>(),
        child: const _View(),
      );
}

class _View extends StatelessWidget {
  const _View();

  Future<void> _promptAdd(BuildContext context) async {
    final cubit = context.read<CategoriesCubit>();
    final name = await showDialog<String>(context: context, builder: (_) => const _NameDialog());
    if (name != null && name.trim().isNotEmpty) cubit.add(name);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('Categories', style: Theme.of(context).textTheme.headlineSmall), toolbarHeight: 72),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _promptAdd(context),
          icon: const Icon(Icons.add),
          label: const Text('New category'),
        ),
        body: BlocConsumer<CategoriesCubit, CategoriesState>(
          listenWhen: (_, s) => s.error != null,
          listener: (context, s) =>
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.error!))),
          builder: (context, s) {
            if (s.loading) return const Center(child: CircularProgressIndicator());
            if (s.categories.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('No categories yet. Tap New category to add the first one.', textAlign: TextAlign.center, style: TextStyle(color: muted))));
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              children: [
                for (final c in s.categories)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.fromLTRB(20, 6, 8, 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      title: Text(c.name, style: Theme.of(context).textTheme.titleMedium),
                      subtitle: Text('Tap to manage spaces', style: Theme.of(context).textTheme.bodySmall),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Delete ${c.name}',
                        onPressed: () async {
                          final cubit = context.read<CategoriesCubit>();
                          if (await confirmDelete(context, title: 'Delete ${c.name}?', message: 'The category is removed. It must have no spaces.')) {
                            cubit.remove(c.id);
                          }
                        },
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(builder: (_) => SpacesPage(category: c)),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      );
}

class _NameDialog extends StatefulWidget {
  const _NameDialog();

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('New category'),
        content: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Category name, e.g. Podcast Studios'),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
            onPressed: () => Navigator.pop(context, _controller.text),
            child: const Text('Add'),
          ),
        ],
      );
}
