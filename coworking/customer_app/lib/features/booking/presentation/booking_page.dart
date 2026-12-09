import 'package:coworking_shared/coworking_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../auth/presentation/auth_cubit.dart';
import 'booking_cubit.dart';

class BookingPage extends StatelessWidget {
  const BookingPage({super.key, required this.space});

  final Space space;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => GetIt.I<BookingCubit>(param1: space, param2: context.read<AuthCubit>().state.user!),
        child: const _View(),
      );
}

class _View extends StatelessWidget {
  const _View();

  Future<void> _pickDate(BuildContext context, BookingState s) async {
    final cubit = context.read<BookingCubit>();
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: s.date,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: today.add(const Duration(days: 90)),
    );
    if (picked != null) cubit.selectDate(picked);
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<BookingCubit, BookingState>(
        // Only react to the moment of success: later stream updates keep done=true and would pop again.
        listenWhen: (prev, s) => s.error != null || (!prev.done && s.done),
        listener: (context, s) {
          if (s.done) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Room booked!')));
            Navigator.pop(context);
          } else if (s.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.error!)));
          }
        },
        builder: (context, s) {
          final cubit = context.read<BookingCubit>();
          final text = Theme.of(context).textTheme;
          Widget section(String title, Widget child) => Padding(
                padding: const EdgeInsets.only(bottom: 28),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: text.titleMedium),
                  const SizedBox(height: 12),
                  child,
                ]),
              );
          return Scaffold(
            appBar: AppBar(title: Text(s.space.name, style: text.titleMedium)),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                section(
                  'Choose a room',
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                    child: Wrap(alignment: WrapAlignment.center, spacing: 12, runSpacing: 20, children: [
                      for (var r = 1; r <= s.space.roomCount; r++)
                        _RoomTile(room: r, seats: s.space.seatsPerRoom, selected: s.room == r, onTap: () => cubit.selectRoom(r)),
                    ]),
                  ),
                ),
                section(
                  'Amount of guests',
                  Row(children: [
                    _StepButton(Icons.remove, s.seats > 1 ? () => cubit.setSeats(s.seats - 1) : null),
                    SizedBox(width: 56, child: Text('${s.seats}', textAlign: TextAlign.center, style: text.headlineSmall)),
                    _StepButton(Icons.add, s.seats < s.space.seatsPerRoom ? () => cubit.setSeats(s.seats + 1) : null),
                    const SizedBox(width: 12),
                    Text('max ${s.space.seatsPerRoom}', style: text.bodySmall),
                  ]),
                ),
                section(
                  'Reservation date',
                  ActionChip(
                    avatar: const Icon(Icons.calendar_today, size: 18),
                    label: Text(DateFormat('EEEE, d MMMM').format(s.date)),
                    onPressed: () => _pickDate(context, s),
                  ),
                ),
                section(
                  'Available time slots',
                  s.room == null
                      ? Text('Pick a room to see which slots are free.', style: text.bodySmall)
                      : s.loading
                          ? const LinearProgressIndicator()
                          : Wrap(spacing: 10, runSpacing: 10, children: [
                              for (final slot in timeSlots)
                                ChoiceChip(
                                  label: Text(slot),
                                  selected: s.slot == slot,
                                  labelStyle: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: s.slot == slot ? Colors.white : (cubit.isUnavailable(s.room!, slot) ? muted.withValues(alpha: 0.5) : null),
                                  ),
                                  onSelected: cubit.isUnavailable(s.room!, slot) ? null : (_) => cubit.selectSlot(slot),
                                ),
                            ]),
                ),
              ],
            ),
            bottomNavigationBar: Container(
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(
                      s.room == null || s.slot == null
                          ? 'Choose a room and a time slot'
                          : 'Room ${s.room} · ${s.slot} · ${s.seats} ${s.seats == 1 ? 'guest' : 'guests'}',
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    FilledButton(
                      onPressed: s.canSubmit ? cubit.submit : null,
                      child: s.submitting
                          ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                          : const Text('Confirm booking'),
                    ),
                  ]),
                ),
              ),
            ),
          );
        },
      );
}

class _StepButton extends StatelessWidget {
  const _StepButton(this.icon, this.onPressed);

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton.filled(
        style: IconButton.styleFrom(
          backgroundColor: brand,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFE9EBF5),
          fixedSize: const Size(48, 48),
        ),
        onPressed: onPressed,
        icon: Icon(icon),
      );
}

/// A table seen from above with its chairs either side, like the floor plan in the brief.
class _RoomTile extends StatelessWidget {
  const _RoomTile({required this.room, required this.seats, required this.selected, required this.onTap});

  final int room;
  final int seats;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.primary : scheme.outlineVariant;
    Widget chairs(int n) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < n; i++)
              Container(
                width: 12,
                height: 22,
                margin: const EdgeInsets.symmetric(vertical: 3),
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
              ),
          ],
        );
    return Semantics(
      button: true,
      selected: selected,
      label: 'Room $room, $seats seats',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
            chairs((seats + 1) ~/ 2),
            const SizedBox(width: 6),
            Container(
              width: 56,
              height: 28.0 * ((seats + 1) ~/ 2),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? scheme.primary : scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('$room', style: TextStyle(color: selected ? scheme.onPrimary : scheme.onSurface, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(width: 6),
            chairs(seats ~/ 2),
          ]),
        ),
      ),
    );
  }
}
