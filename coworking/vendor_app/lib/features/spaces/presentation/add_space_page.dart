import 'package:coworking_shared/coworking_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import 'add_space_cubit.dart';

class AddSpacePage extends StatelessWidget {
  const AddSpacePage({super.key, required this.category});

  final WorkspaceCategory category;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => GetIt.I<AddSpaceCubit>(param1: category.id),
        child: _Form(category: category),
      );
}

class _Form extends StatefulWidget {
  const _Form({required this.category});

  final WorkspaceCategory category;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _rooms = TextEditingController();
  int _seats = maxSeatsPerRoom;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _rooms.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    final cubit = context.read<AddSpaceCubit>();
    // Downscaled so the base64 string stays far below Firestore's 1 MB document limit.
    final file = await ImagePicker().pickImage(source: source, maxWidth: 800, imageQuality: 60);
    if (file != null) cubit.setImage(await file.readAsBytes());
  }

  void _submit() {
    if (!_key.currentState!.validate()) return;
    context.read<AddSpaceCubit>().submit(
          name: _name.text,
          description: _description.text,
          roomCount: int.parse(_rooms.text),
          seatsPerRoom: _seats,
        );
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;

  @override
  Widget build(BuildContext context) => BlocConsumer<AddSpaceCubit, AddSpaceState>(
        listener: (context, s) {
          if (s.saved) Navigator.pop(context);
          if (s.error != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.error!)));
        },
        builder: (context, s) => Scaffold(
          appBar: AppBar(title: Text('New space', style: Theme.of(context).textTheme.headlineSmall), toolbarHeight: 72),
          body: Form(
            key: _key,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                Text('Listing under ${widget.category.name}', style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 16),
                TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Name'), validator: _required),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                  validator: _required,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _rooms,
                  decoration: const InputDecoration(labelText: 'Number of rooms / workstations'),
                  keyboardType: TextInputType.number,
                  validator: (v) => (int.tryParse(v ?? '') ?? 0) < 1 ? 'Enter at least 1' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _seats,
                  decoration: const InputDecoration(prefixText: 'Seats per room:   '),
                  items: [for (var i = 1; i <= maxSeatsPerRoom; i++) DropdownMenuItem(value: i, child: Text('$i'))],
                  onChanged: (v) => setState(() => _seats = v!),
                ),
                const SizedBox(height: 12),
                Text('Every room runs the same daily slots: ${timeSlots.join(', ')}', style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: s.image != null
                      ? Image.memory(s.image!, height: 180, width: double.infinity, fit: BoxFit.cover)
                      : Container(
                          height: 120,
                          color: Colors.white,
                          alignment: Alignment.center,
                          child: const Column(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.add_photo_alternate_outlined, size: 32, color: muted),
                            SizedBox(height: 6),
                            Text('Add a photo of the space', style: TextStyle(color: muted)),
                          ]),
                        ),
                ),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: FilledButton.tonalIcon(style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)), onPressed: () => _pick(ImageSource.gallery), icon: const Icon(Icons.photo_library_outlined), label: const Text('Gallery'))),
                  const SizedBox(width: 10),
                  Expanded(child: FilledButton.tonalIcon(style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)), onPressed: () => _pick(ImageSource.camera), icon: const Icon(Icons.photo_camera_outlined), label: const Text('Camera'))),
                ]),
                const SizedBox(height: 12),
                ListTile(
                  tileColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  leading: const Icon(Icons.my_location, color: brand),
                  title: Text(s.locating
                      ? 'Getting device location…'
                      : s.location == null
                          ? 'Location unavailable'
                          : s.location!.address.isNotEmpty ? s.location!.address : '${s.location!.latitude.toStringAsFixed(5)}, ${s.location!.longitude.toStringAsFixed(5)}'),
                  trailing: IconButton(icon: const Icon(Icons.refresh), tooltip: 'Retry', onPressed: s.locating ? null : context.read<AddSpaceCubit>().locate),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: s.saving ? null : _submit,
                  child: s.saving ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white)) : const Text('Save space'),
                ),
              ],
            ),
          ),
        ),
      );
}
