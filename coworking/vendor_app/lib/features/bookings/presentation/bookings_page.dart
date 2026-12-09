import 'package:coworking_shared/coworking_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import 'bookings_cubit.dart';

class BookingsPage extends StatelessWidget {
  const BookingsPage({super.key, required this.space});

  final Space space;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => GetIt.I<BookingsCubit>(param1: space.id),
        child: Scaffold(
          appBar: AppBar(title: Text(space.name, style: Theme.of(context).textTheme.headlineSmall), toolbarHeight: 72),
          body: BlocBuilder<BookingsCubit, BookingsState>(
            builder: (context, s) {
              if (s.loading) return const Center(child: CircularProgressIndicator());
              if (s.error != null) return Center(child: Text(s.error!));
              if (s.bookings.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('No bookings yet. New bookings show up here as they happen.', textAlign: TextAlign.center, style: TextStyle(color: muted))));
              return ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), children: _grouped(context, s.bookings));
            },
          ),
        ),
      );

  List<Widget> _grouped(BuildContext context, List<Booking> bookings) {
    final widgets = <Widget>[];
    String? currentDay;
    for (final b in bookings) {
      final day = dateKey(b.date);
      if (day != currentDay) {
        currentDay = day;
        widgets.add(Padding(
          padding: const EdgeInsets.fromLTRB(0, 16, 0, 10),
          child: Text(DateFormat('EEEE, d MMMM').format(DateTime.parse(day)), style: Theme.of(context).textTheme.titleMedium),
        ));
      }
      widgets.add(Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
        child: ListTile(
          leading: CircleAvatar(backgroundColor: brand, foregroundColor: Colors.white, child: Text('${b.roomNumber}')),
          title: Text('${b.slot} · Room ${b.roomNumber}', style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text('${b.seats} ${b.seats == 1 ? 'guest' : 'guests'} · ${b.customerEmail}'),
        ),
      ));
    }
    return widgets;
  }
}
