import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'room_list_page.dart';
import 'room_type.dart';
import 'screens/ai_assistant_screen.dart';
import 'screens/hotel_map_screen.dart';
import 'validators.dart';

/// First screen: the booking form.
class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key, this.onSave});

  /// Saves the booking to Firestore. Left null in widget tests,
  /// so the existing tests don't need Firebase.
  final Future<void> Function(Map<String, dynamic> booking)? onSave;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkIn;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;
  String? _dateError;
  String? _policyError;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkIn ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _checkIn = picked;
      _dateError = null;
    });
  }

  Future<void> _submit() async {
    final formIsValid = _formKey.currentState!.validate();
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);
    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });
    if (!formIsValid || dateError != null || policyError != null) return;

    final guest = _nameController.text.trim();
    final checkInText = MaterialLocalizations.of(context)
        .formatShortDate(_checkIn!);

    // Lab 07: save the booking to the Firestore `reservations` collection.
    if (widget.onSave != null) {
      try {
        await widget.onSave!({
          'guestName': guest,
          'phone': _phoneController.text.trim(),
          'checkIn': _checkIn,
          'guests': _guests.round(),
          'room': _room.name,
          'breakfast': _breakfast,
          'hotelName': 'Riverside Kuching Hotel',
        });
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save booking: $e')),
        );
        return;
      }
      if (!mounted) return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Booking saved for $guest'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RoomListPage(
          preferred: _room,
          guests: _guests.round(),
          checkIn: checkInText,
        ),
      ),
    );
  }

  String _roomLabel(RoomPreference room) => switch (room) {
    RoomPreference.single => 'Single',
    RoomPreference.double => 'Double',
    RoomPreference.family => 'Family',
  };

  // VISUAL CHANGE 3: filled, rounded text fields with an icon in front.
  InputDecoration _fieldDecoration(String label, IconData icon) {
    final scheme = Theme.of(context).colorScheme;
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: scheme.primaryContainer.withValues(alpha: 0.25),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
  }

  // ANIMATION 2: the date and policy errors fade and slide open instead of popping in.
  Widget _animatedError(String? message, String id) {
    final errorColor = Theme.of(context).colorScheme.error;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SizeTransition(sizeFactor: animation, child: child),
        );
      },
      layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
        return Stack(
          alignment: Alignment.topLeft,
          children: [...previousChildren, ?currentChild],
        );
      },
      child: message == null
          ? SizedBox.shrink(key: ValueKey<String>('$id-none'))
          : Padding(
              key: ValueKey<String>('$id-error'),
              padding: const EdgeInsets.only(top: 6, left: 12),
              child: Row(
                children: [
                  Icon(Icons.error_outline, size: 16, color: errorColor),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      message,
                      style: TextStyle(color: errorColor, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final checkIn = _checkIn;
    final guests = _guests.round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Room'),
        centerTitle: true,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        // Lab 07/08: map, Gemini assistant and sign-out buttons.
        actions: [
          // Lab 08 Part B: open the hotel map.
          IconButton(
            tooltip: 'Find hotels on the map',
            icon: const Icon(Icons.map_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const HotelMapScreen(),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Ask AI',
            icon: const Icon(Icons.auto_awesome),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const AiAssistantScreen(),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _WelcomeBanner(),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Guest details',
                icon: Icons.person_outline,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: _fieldDecoration(
                      'Guest name',
                      Icons.badge_outlined,
                    ),
                    validator: validateName,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: _fieldDecoration(
                      'Phone number',
                      Icons.phone_outlined,
                    ),
                    validator: validatePhone,
                  ),
                ],
              ),
              _SectionCard(
                title: 'Your stay',
                icon: Icons.hotel_outlined,
                children: [
                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      checkIn == null
                          ? 'Choose check-in date'
                          : MaterialLocalizations.of(context)
                                .formatShortDate(checkIn),
                    ),
                  ),
                  _animatedError(_dateError, 'date'),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.group_outlined, color: scheme.primary),
                      const SizedBox(width: 8),
                      const Text('Guests:'),
                      const SizedBox(width: 8),
                      // ANIMATION 3: the guest number pops in with a scale animation.
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                              return ScaleTransition(
                                scale: animation,
                                child: child,
                              );
                            },
                        child: Text(
                          '$guests',
                          key: ValueKey<int>(guests),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _guests,
                    min: 1,
                    max: 6,
                    divisions: 5,
                    label: guests.toString(),
                    onChanged: (double value) =>
                        setState(() => _guests = value),
                  ),
                  const SizedBox(height: 8),
                  const Text('Room type'),
                  const SizedBox(height: 8),
                  SegmentedButton<RoomPreference>(
                    segments: const [
                      ButtonSegment(
                        value: RoomPreference.single,
                        label: Text('Single'),
                        icon: Icon(Icons.single_bed),
                      ),
                      ButtonSegment(
                        value: RoomPreference.double,
                        label: Text('Double'),
                        icon: Icon(Icons.bed),
                      ),
                      ButtonSegment(
                        value: RoomPreference.family,
                        label: Text('Family'),
                        icon: Icon(Icons.family_restroom),
                      ),
                    ],
                    selected: {_room},
                    onSelectionChanged: (Set<RoomPreference> next) =>
                        setState(() => _room = next.first),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Selected: ${_roomLabel(_room)} room',
                    key: const Key('selectedRoom'),
                  ),
                ],
              ),
              _SectionCard(
                title: 'Extras and policy',
                icon: Icons.room_service_outlined,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.free_breakfast_outlined),
                    title: const Text('Include breakfast'),
                    value: _breakfast,
                    onChanged: (bool value) =>
                        setState(() => _breakfast = value),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('I accept the hotel policy'),
                    value: _accepted,
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (bool? value) {
                      setState(() {
                        _accepted = value ?? false;
                        _policyError = null;
                      });
                    },
                  ),
                  _animatedError(_policyError, 'policy'),
                ],
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: scheme.tertiary,
                  foregroundColor: scheme.onTertiary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Reserve'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// VISUAL CHANGE 2: a gradient welcome banner at the top of the form.
/// ANIMATION 1: the banner fades in and slides up when the screen opens.
class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double value, Widget? child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 24 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [scheme.primary, scheme.tertiary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(Icons.apartment, size: 48, color: scheme.onPrimary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Riverside Kuching Hotel',
                    style: textTheme.titleLarge?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Fill in your details to reserve a room',
                    style: TextStyle(color: scheme.onPrimary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// VISUAL CHANGE 3 (continued): the form is grouped into titled cards.
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: scheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}
