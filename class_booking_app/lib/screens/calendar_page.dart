import 'package:material_ui/material_ui.dart';

import '../models/class_offering.dart';
import '../models/user_profile.dart';
import '../repositories/booking_repository.dart';
import 'booked_classes_page.dart';
import 'profile_page.dart';

class CalendarPage extends StatefulWidget {
  CalendarPage({
    super.key,
    required this.repository,
    required this.userId,
    DateTime? referenceDate,
  }) : referenceDate = referenceDate ?? DateTime.now();

  final BookingRepository repository;
  final String userId;
  final DateTime referenceDate;

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  final List<ClassOffering> _bookedClasses = [];
  List<ClassOffering> _classes = [];
  UserProfile? _profile;
  Object? _loadError;
  var _selectedPageIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final data = await widget.repository.load(widget.userId);
      final bookedClasses = data.classes
          .where(
            (classOffering) => data.bookedClassIds.contains(classOffering.id),
          )
          .toList();

      if (!mounted) {
        return;
      }
      setState(() {
        _profile = data.profile;
        _classes = data.classes;
        _bookedClasses
          ..clear()
          ..addAll(bookedClasses);
      });
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loadError = error;
      });
    }
  }

  Future<bool> _bookClass(ClassOffering classOffering) async {
    if (_bookedClasses.contains(classOffering)) {
      return false;
    }

    final bookedIds = {
      ..._bookedClasses.map((bookedClass) => bookedClass.id),
      classOffering.id,
    };
    await widget.repository.saveBookedClassIds(widget.userId, bookedIds);

    if (!mounted) {
      return true;
    }
    setState(() {
      _bookedClasses.add(classOffering);
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedPageIndex == 0 ? 'Available Classes' : 'My Classes',
        ),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: profile == null
                ? null
                : () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProfilePage(profile: profile),
                      ),
                    );
                  },
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: profile == null
          ? null
          : BottomNavigationBar(
              currentIndex: _selectedPageIndex,
              onTap: (index) {
                setState(() {
                  _selectedPageIndex = index;
                });
              },
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.calendar_month),
                  label: 'Book Class',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.event_available),
                  label: 'My Classes',
                ),
              ],
            ),
    );
  }

  Widget _buildBody() {
    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Could not load booking data.\n$_loadError',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (_profile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return IndexedStack(
      index: _selectedPageIndex,
      children: [
        _ClassCalendar(
          referenceDate: widget.referenceDate,
          classes: _classes,
          onBook: _bookClass,
        ),
        BookedClassesPage(bookedClasses: _bookedClasses),
      ],
    );
  }
}

class _ClassCalendar extends StatefulWidget {
  const _ClassCalendar({
    required this.referenceDate,
    required this.classes,
    required this.onBook,
  });

  final DateTime referenceDate;
  final List<ClassOffering> classes;
  final Future<bool> Function(ClassOffering classOffering) onBook;

  @override
  State<_ClassCalendar> createState() => _ClassCalendarState();
}

class _ClassCalendarState extends State<_ClassCalendar> {
  late final DateTime _firstDay;
  late final DateTime _lastDay;
  late final Map<DateTime, List<ClassOffering>> _classesByDate;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    final year = widget.referenceDate.year;
    final month = widget.referenceDate.month;

    _firstDay = DateTime(year, month);
    _lastDay = DateTime(year, month + 1, 0);
    _classesByDate = {};
    for (final classOffering in widget.classes) {
      if (classOffering.date.year == year &&
          classOffering.date.month == month) {
        _classesByDate
            .putIfAbsent(classOffering.date, () => [])
            .add(classOffering);
      }
    }
  }

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  bool _hasClasses(DateTime date) =>
      _classesByDate.containsKey(_dateOnly(date));

  Future<void> _confirmBooking(ClassOffering classOffering) async {
    final shouldBook = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Book this class?'),
          content: Text(
            'Would you like to book ${classOffering.name} '
            'at ${classOffering.time}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Book'),
            ),
          ],
        );
      },
    );

    if (shouldBook != true || !mounted) {
      return;
    }

    try {
      final wasBooked = await widget.onBook(classOffering);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            wasBooked ? 'Class booked' : 'This class is already booked',
          ),
        ),
      );
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save booking: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedClasses = _selectedDate == null
        ? null
        : _classesByDate[_selectedDate];

    return SafeArea(
      child: Column(
        children: [
          CalendarDatePicker(
            initialDate: _selectedDate,
            firstDate: _firstDay,
            lastDate: _lastDay,
            currentDate: widget.referenceDate,
            selectableDayPredicate: _hasClasses,
            onDateChanged: (date) {
              setState(() {
                _selectedDate = _dateOnly(date);
              });
            },
          ),
          const Divider(height: 1),
          Expanded(
            child: selectedClasses == null
                ? const Center(
                    child: Text('Select an available day to view classes'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: selectedClasses.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final classOffering = selectedClasses[index];
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.fitness_center),
                          title: Text(classOffering.name),
                          subtitle: Text(classOffering.time),
                          onTap: () => _confirmBooking(classOffering),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
