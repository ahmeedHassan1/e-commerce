import 'package:coworking_shared/coworking_shared.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base64_image.dart';
import '../../../core/theme.dart';
import 'space_details_page.dart';

class SpaceCard extends StatelessWidget {
  const SpaceCard(this.space, {super.key});

  final Space space;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => SpaceDetailsPage(space: space)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Hero(tag: 'space-${space.id}', child: Base64Image(space.imageBase64, height: 190)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(space.name, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.meeting_room_outlined, size: 16, color: muted),
                    const SizedBox(width: 4),
                    Text('${space.roomCount} rooms', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(width: 14),
                    const Icon(Icons.event_seat_outlined, size: 16, color: muted),
                    const SizedBox(width: 4),
                    Text('up to ${space.seatsPerRoom} guests', style: Theme.of(context).textTheme.bodySmall),
                  ]),
                ]),
              ),
            ],
          ),
        ),
      );
}
