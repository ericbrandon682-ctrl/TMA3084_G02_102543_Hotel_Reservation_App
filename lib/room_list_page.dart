import 'package:flutter/material.dart';

import 'room_type.dart';

/// Second screen: one expansion panel for each room type.
class RoomListPage extends StatefulWidget {
  const RoomListPage({
    super.key,
    required this.preferred,
    required this.guests,
    required this.checkIn,
  });

  final RoomPreference preferred;
  final int guests;
  final String checkIn;

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage> {
  late final List<RoomType> _rooms;

  @override
  void initState() {
    super.initState();
    _rooms = buildRooms(widget.preferred);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Your Room'),
        centerTitle: true,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // VISUAL CHANGE 4: a summary card for the stay instead of a plain ListTile.
            _StaySummary(checkIn: widget.checkIn, guests: widget.guests),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ExpansionPanelList(
                expansionCallback: (int index, bool isExpanded) {
                  setState(() => _rooms[index].isExpanded = isExpanded);
                },
                children: _rooms.map<ExpansionPanel>((RoomType room) {
                  final isPick = room.preference == widget.preferred;
                  return ExpansionPanel(
                    isExpanded: room.isExpanded,
                    canTapOnHeader: true,
                    headerBuilder: (BuildContext context, bool isExpanded) {
                      // VISUAL CHANGE 5: icon in a coloured circle and the price under the name.
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isPick
                              ? scheme.tertiaryContainer
                              : scheme.primaryContainer,
                          foregroundColor: isPick
                              ? scheme.onTertiaryContainer
                              : scheme.onPrimaryContainer,
                          child: Icon(room.icon),
                        ),
                        title: Text(
                          room.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          isPick
                              ? 'RM ${room.pricePerNight} / night  •  your pick'
                              : 'RM ${room.pricePerNight} / night',
                        ),
                      );
                    },
                    body: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: scheme.primary),
                          const SizedBox(width: 12),
                          Expanded(child: Text(room.description)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StaySummary extends StatelessWidget {
  const _StaySummary({required this.checkIn, required this.guests});

  final String checkIn;
  final int guests;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textStyle = TextStyle(
      color: scheme.onPrimaryContainer,
      fontWeight: FontWeight.w600,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.event_available, color: scheme.onPrimaryContainer),
          const SizedBox(width: 8),
          Expanded(child: Text('Check-in $checkIn', style: textStyle)),
          Icon(Icons.group_outlined, color: scheme.onPrimaryContainer),
          const SizedBox(width: 8),
          Text('$guests guests', style: textStyle),
        ],
      ),
    );
  }
}
