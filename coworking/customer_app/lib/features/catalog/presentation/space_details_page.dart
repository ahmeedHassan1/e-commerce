import 'package:coworking_shared/coworking_shared.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base64_image.dart';
import '../../../core/theme.dart';
import '../../booking/presentation/booking_page.dart';

class SpaceDetailsPage extends StatelessWidget {
  const SpaceDetailsPage({super.key, required this.space});

  final Space space;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 300,
          leading: Padding(
            padding: const EdgeInsets.all(8),
            child: IconButton.filled(
              style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: ink),
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Hero(tag: 'space-${space.id}', child: Base64Image(space.imageBase64, height: 300)),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(space.name, style: text.headlineSmall),
              const SizedBox(height: 8),
              Text(space.description, style: text.bodyMedium?.copyWith(color: muted)),
              const SizedBox(height: 24),
              Row(children: [
                _Stat(Icons.meeting_room_outlined, '${space.roomCount}', 'rooms'),
                const SizedBox(width: 12),
                _Stat(Icons.event_seat_outlined, '${space.seatsPerRoom}', 'guests each'),
                const SizedBox(width: 12),
                _Stat(Icons.schedule, '${timeSlots.length}', 'daily slots'),
              ]),
              const SizedBox(height: 24),
              Text('Daily time slots', style: text.titleMedium),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final t in timeSlots)
                  Chip(label: Text(t), padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2)),
              ]),
              const SizedBox(height: 24),
              Row(children: [
                const Icon(Icons.place_outlined, color: muted),
                const SizedBox(width: 8),
                Expanded(child: Text(space.locationLabel, style: text.bodySmall)),
              ]),
            ]),
          ),
        ),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => BookingPage(space: space)),
            ),
            child: const Text('Book a room'),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.icon, this.value, this.label);

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: brand),
            const SizedBox(height: 10),
            Text(value, style: Theme.of(context).textTheme.titleLarge),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      );
}
