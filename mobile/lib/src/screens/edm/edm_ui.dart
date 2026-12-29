import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/src/screens/profile/student_profile.dart';
import 'package:mobile/src/screens/profile/organiser_profile.dart';
import 'package:mobile/src/screens/recommendation/recommendation_section.dart';

import '../calendar/calendar_page.dart';

// Colours from the group's original design.
class EdmColors {
  static const green = Color(0xFF38755B),
      yellow = Color(0xFFF8DF89),
      blue = Color(0xFFBFDDF2),
      pink = Color(0xFFF4C4D4),
      white = Color(0xFFFAFAF7),
      ink = Color(0xFF1F3A2E),
      muted = Color(0xFF5B6F66),
      tint = Color(0xFFE3EFE8),
      border = Color(0xFFCBD3CC);
}

ThemeData edmTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: EdmColors.green,
      primary: EdmColors.green,
      surface: EdmColors.white,
      onSurface: EdmColors.ink,
    ),
    scaffoldBackgroundColor: EdmColors.white,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: EdmColors.ink,
      displayColor: EdmColors.ink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: EdmColors.white,
      foregroundColor: EdmColors.ink,
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: EdmColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: EdmColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: EdmColors.border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: EdmColors.green,
        foregroundColor: EdmColors.white,
        minimumSize: const Size(0, 54),
        shape: shape,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: EdmColors.green,
        minimumSize: const Size(0, 48),
        shape: shape,
      ),
    ),
  );
}

const edmCores = [
  'Leadership',
  'Volunteerism',
  'Sports',
  'Culture',
  'Entrepreneurship',
];
const edmActivities = [
  'Workshop',
  'Competition',
  'Seminar',
  'Festival',
  'Volunteer programme',
  'Other',
];
const edmLevels = ['School', 'University', 'National', 'International'];
const edmModes = ['Physical', 'Online', 'Hybrid'];
const pending = 'Pending Verification',
    published = 'Published',
    rejected = 'Rejected',
    cancelled = 'Cancelled';
Color coreColor(String core) => switch (core) {
  'Leadership' => EdmColors.yellow,
  'Volunteerism' => EdmColors.pink,
  'Sports' => EdmColors.blue,
  'Entrepreneurship' => EdmColors.green,
  _ => EdmColors.tint,
};
IconData coreIcon(String core) => switch (core) {
  'Leadership' => Icons.workspace_premium_outlined,
  'Volunteerism' => Icons.people_outline,
  'Sports' => Icons.emoji_events_outlined,
  'Culture' => Icons.palette_outlined,
  _ => Icons.lightbulb_outline,
};
String dateLabel(DateTime d) =>
    '${d.day} ${const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][d.month - 1]} ${d.year}';
String timeLabel(BuildContext c, DateTime d) =>
    TimeOfDay.fromDateTime(d).format(c);
void tell(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
Future<T?> go<T>(BuildContext context, Widget page) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));

// Local demo model; replace with your team's Supabase EVENT model later.
const _positions = [
  'Director',
  'Vice Director',
  'Secretary',
  'Assistant Secretary',
  'Treasurer',
  'Assistant Treasurer',
  'Head of Department',
  'Committee Member',
];

class EdmMember {
  const EdmMember(this.matric, this.position);
  final String matric, position;
}

Widget _roster(
  List<EdmMember> members, {
  void Function(int)? edit,
  void Function(int)? remove,
}) => Column(
  children: [
    for (int i = 0; i < members.length; i++)
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: panel(
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      members[i].position,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text('Matric number: ${members[i].matric}'),
                  ],
                ),
              ),
              if (edit != null)
                IconButton(
                  tooltip: 'Edit member',
                  onPressed: () => edit(i),
                  icon: const Icon(Icons.edit_outlined),
                ),
              if (remove != null)
                IconButton(
                  tooltip: 'Remove member',
                  onPressed: () => remove(i),
                  icon: const Icon(Icons.delete_outline),
                ),
            ],
          ),
          color: EdmColors.tint,
          border: false,
        ),
      ),
  ],
);

class EdmEvent {
  EdmEvent({
    required this.id,
    required this.orgaId,
    required this.organiser,
    required this.name,
    required this.description,
    required this.core,
    required this.activity,
    required this.level,
    required this.mode,
    required this.venue,
    required this.start,
    required this.end,
    required this.approvalCode,
    required this.status,
    this.fee = 0,
    this.registrationRequired = true,
    this.quota,
    this.registrationStart,
    this.deadline,
    this.poster,
    this.posterUrl,
    this.rejectionReason,
    this.confirmedCount = 0,
    this.committee = const [],
  });
  final List<EdmMember> committee;
  final String id,
      orgaId,
      organiser,
      name,
      description,
      core,
      activity,
      level,
      mode,
      venue,
      approvalCode;
  final DateTime start, end;
  final double fee;
  final bool registrationRequired;
  final int? quota;
  final DateTime? registrationStart, deadline;
  final Uint8List? poster;
  final String? posterUrl;
  String status;
  String? rejectionReason;
  int confirmedCount;
  String get registrationStatus {
    final now = DateTime.now();
    if (status != published || !now.isBefore(start)) return 'Closed';
    if (!registrationRequired) return 'Not required';
    if (registrationStart != null && now.isBefore(registrationStart!))
      return 'Not yet open';
    if (deadline != null && !now.isBefore(deadline!)) return 'Closed';
    if (quota != null && confirmedCount >= quota!) return 'Full';
    return 'Registration open';
  }
}

class EdmDemoStore extends ChangeNotifier {
  EdmDemoStore() {
    final base = DateTime.now().add(const Duration(days: 7));
    DateTime at(int day, int hour) =>
        DateTime(base.year, base.month, base.day + day, hour);
    EdmEvent sample(
      String id,
      String name,
      String core,
      String venue,
      int day,
      int? quota,
      int count, {
      String status = published,
    }) => EdmEvent(
      id: id,
      orgaId: 'demo-organiser',
      organiser: 'Student Council',
      name: name,
      description: 'A campus activity to develop practical skills and connect with other students.',
      core: core,
      activity: core == 'Sports' ? 'Competition' : 'Workshop',
      level: 'University',
      mode: 'Physical',
      venue: venue,
      start: at(day, 9),
      end: at(day, 13),
      deadline: at(day - 1, 18),
      approvalCode: 'DEMO-$id',
      status: status,
      quota: quota,
      confirmedCount: count,
    );
    events.addAll([
      sample(
        'E001',
        'Campus Leadership Workshop',
        'Leadership',
        'Dewan Utama',
        0,
        60,
        42,
      ),
      sample(
        'E002',
        'Beach Clean-Up Day',
        'Volunteerism',
        'USM Main Campus',
        2,
        null,
        18,
      ),
      sample(
        'E003',
        'Desasiswa Futsal Cup',
        'Sports',
        'USM Sports Complex',
        4,
        40,
        40,
      ),
      sample(
        'E004',
        'Campus Culture Day',
        'Culture',
        'Dewan Budaya',
        6,
        100,
        0,
        status: pending,
      ),
    ]);
  }
  final List<EdmEvent> events = [];
  final Set<String> bookmarks = {};

  // Synchronise saved bookmarks from Supabase.
  void setBookmarks(Set<String> ids) {
    bookmarks
      ..clear()
      ..addAll(ids);

    notifyListeners();
  }

  // Update the bookmark icon after a successful database operation.
  void setBookmarkStatus(String id, bool isBookmarked) {
    if (isBookmarked) {
      bookmarks.add(id);
    } else {
      bookmarks.remove(id);
    }

    notifyListeners();
  }

  void toggleBookmark(String id) {
    if (!bookmarks.add(id)) bookmarks.remove(id);
    notifyListeners();
  }

  bool duplicateCode(String code, String? exceptId) => events.any(
    (e) =>
        e.id != exceptId && e.approvalCode.toUpperCase() == code.toUpperCase(),
  );
  void save(EdmEvent event) {
    final i = events.indexWhere((e) => e.id == event.id);
    if (i < 0) {
      events.add(event);
    } else {
      events[i] = event;
    }
    notifyListeners();
  }

  void decide(EdmEvent e, bool approve, {String? reason}) {
    if (e.status != pending) return;
    e.status = approve ? published : rejected;
    e.rejectionReason = approve ? null : reason;
    notifyListeners();
  }

  void cancel(EdmEvent e) {
    e.status = cancelled;
    notifyListeners();
  }
}

typedef EdmEventAction = void Function(BuildContext context, EdmEvent event);

class EdmPill extends StatelessWidget {
  const EdmPill(this.text, this.color, {super.key});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(30),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: color == EdmColors.green ? EdmColors.white : EdmColors.ink,
      ),
    ),
  );
}

Widget heading(String text) => Text(
  text,
  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
);
Widget panel(
  Widget child, {
  Color color = EdmColors.white,
  bool border = true,
}) => Container(
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(20),
    border: border ? Border.all(color: EdmColors.border) : null,
  ),
  child: child,
);
Widget poster(EdmEvent e, {double height = 180}) => Container(
  height: height,
  width: double.infinity,
  color: coreColor(e.core),
  child: e.poster != null
      ? Image.memory(e.poster!, fit: BoxFit.cover)
      : e.posterUrl != null && e.posterUrl!.isNotEmpty
      ? Image.network(
          e.posterUrl!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              const Center(child: Text('Poster unavailable')),
        )
      : Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(coreIcon(e.core), size: 40),
              const SizedBox(height: 8),
              const Text('Event poster'),
            ],
          ),
        ),
);

class EdmDiscoverPage extends StatefulWidget {
  const EdmDiscoverPage({
    super.key,
    required this.store,
    this.studentName = 'Aisha',
    this.recommendedIds = const [],
    this.onRegister,
    this.onBookmark,
    this.liveRecommendations = false,
  });
  final bool liveRecommendations;
  final EdmDemoStore store;
  final String studentName;
  final List<String> recommendedIds;
  final EdmEventAction? onRegister, onBookmark;
  @override
  State<EdmDiscoverPage> createState() => _EdmDiscoverPageState();
}

class _EdmDiscoverPageState extends State<EdmDiscoverPage> {
  String query = '',
      core = 'All',
      level = 'All',
      activity = 'All',
      mode = 'All',
      registration = 'All';
  DateTime? day;
  bool matches(EdmEvent e) =>
      e.status == published &&
      e.end.isAfter(DateTime.now()) &&
      (core == 'All' || e.core == core) &&
      (level == 'All' || e.level == level) &&
      (activity == 'All' || e.activity == activity) &&
      (mode == 'All' || e.mode == mode) &&
      (registration == 'All' || e.registrationStatus == registration) &&
      (day == null || DateUtils.isSameDay(day, e.start)) &&
      '${e.name} ${e.organiser} ${e.venue}'.toLowerCase().contains(
        query.toLowerCase().trim(),
      );
  void details(EdmEvent e) => go(
    context,
    EdmDetailsPage(
      store: widget.store,
      event: e,
      onRegister: widget.onRegister,
      onBookmark: widget.onBookmark,
    ),
  );
  Future<void> filters() async {
    var l = level, a = activity, m = mode, r = registration;
    DateTime? d = day;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, local) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading('Filter events'),
                const SizedBox(height: 16),
                dropdown('Event level', l, [
                  'All',
                  ...edmLevels,
                ], (v) => local(() => l = v)),
                const SizedBox(height: 12),
                dropdown('Activity type', a, [
                  'All',
                  ...edmActivities,
                ], (v) => local(() => a = v)),
                const SizedBox(height: 12),
                dropdown('Mode', m, [
                  'All',
                  ...edmModes,
                ], (v) => local(() => m = v)),
                const SizedBox(height: 12),
                dropdown('Registration status', r, [
                  'All',
                  'Registration open',
                  'Full',
                  'Closed',
                  'Not yet open',
                  'Not required',
                ], (v) => local(() => r = v)),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: d ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) local(() => d = picked);
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(d == null ? 'Any date' : dateLabel(d!)),
                ),
                TextButton(
                  onPressed: () => local(() {
                    l = 'All';
                    a = 'All';
                    m = 'All';
                    r = 'All';
                    d = null;
                  }),
                  child: const Text('Reset filters'),
                ),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      level = l;
                      activity = a;
                      mode = m;
                      registration = r;
                      day = d;
                    });
                    Navigator.pop(ctx);
                  },
                  child: const Text('Apply filters'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  int tab = 0;
  DateTime? calendarDay;

  Widget eventList({required bool saved}) {
    final home = widget;
    return AnimatedBuilder(
      animation: home.store,
      builder: (context, _) {
        final now = DateTime.now();
        final events = home.store.events.where((event) {
          if (event.status != published || !event.end.isAfter(now)) {
            return false;
          }
          if (saved) return home.store.bookmarks.contains(event.id);
          return calendarDay == null ||
              DateUtils.isSameDay(calendarDay, event.start);
        }).toList()..sort((a, b) => a.start.compareTo(b.start));

        return SafeArea(
          child: ListView(
            primary: false,
            key: PageStorageKey(saved ? 'saved' : 'calendar'),
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                saved ? 'Saved events' : 'Event calendar',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              if (!saved) ...[
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        calendarDay == null
                            ? 'Choose date'
                            : dateLabel(calendarDay!),
                      ),
                      onPressed: () async {
                        final selected = await showDatePicker(
                          context: context,
                          initialDate: calendarDay ?? now,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100, 12, 31),
                        );
                        if (mounted && selected != null) {
                          setState(() => calendarDay = selected);
                        }
                      },
                    ),
                    if (calendarDay != null)
                      TextButton(
                        onPressed: () => setState(() => calendarDay = null),
                        child: const Text('Show all'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              if (events.isEmpty)
                Text(
                  saved
                      ? 'Tap the bookmark on Home to save an upcoming event.'
                      : 'No upcoming events for this selection.',
                ),
              for (final event in events)
                Card(
                  elevation: 0,
                  color: Colors.white,
                  child: ListTile(
                    leading: Icon(
                      saved ? Icons.bookmark : Icons.event,
                      color: EdmColors.green,
                    ),
                    title: Text(event.name),
                    subtitle: Text(
                      '${dateLabel(event.start)} · '
                      '${timeLabel(context, event.start)}\n${event.venue}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => EdmDetailsPage(
                          store: home.store,
                          event: event,
                          onRegister: home.onRegister,
                          onBookmark: home.onBookmark,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.store,
    builder: (context, _) {
      final items = widget.store.events.where(matches).toList()
        ..sort((a, b) => a.start.compareTo(b.start));
      final recommended = items
          .where((e) => widget.recommendedIds.contains(e.id))
          .toList();
      final discover = SafeArea(
        child: ListView(
          primary: false,
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Welcome back',
              style: TextStyle(color: EdmColors.muted),
            ),
            Text(
              'Hi, ${widget.studentName}',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (s) => setState(() => query = s),
                    decoration: const InputDecoration(
                      hintText: 'Search events, clubs, venues',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: filters,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(54, 54),
                    padding: const EdgeInsets.all(15),
                  ),
                  child: const Icon(Icons.tune),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', ...edmCores]
                    .map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(s),
                          selected: core == s,
                          selectedColor: EdmColors.green,
                          backgroundColor: s == 'All'
                              ? EdmColors.tint
                              : coreColor(s),
                          labelStyle: TextStyle(
                            color: core == s || s == 'Entrepreneurship'
                                ? EdmColors.white
                                : EdmColors.ink,
                            fontWeight: FontWeight.w700,
                          ),
                          showCheckmark: false,
                          onSelected: (_) => setState(() => core = s),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 24),
            if (widget.liveRecommendations) ...[
              const RecommendationSection(),
              const SizedBox(height: 24),
            ] else if (recommended.isNotEmpty) ...[
              heading('✧  Recommended for you'),
              const SizedBox(height: 12),
              InkWell(
                onTap: () => details(recommended.first),
                borderRadius: BorderRadius.circular(22),
                child: panel(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EdmPill(recommended.first.core, EdmColors.white),
                      const SizedBox(height: 10),
                      heading(recommended.first.name),
                      const SizedBox(height: 8),
                      Text(
                        '${dateLabel(recommended.first.start)} · ${timeLabel(context, recommended.first.start)}',
                      ),
                      Text(
                        '${recommended.first.venue} · ${recommended.first.organiser}',
                      ),
                      const SizedBox(height: 12),
                      if (recommended.first.quota != null) ...[
                        Text(
                          '${recommended.first.confirmedCount} / ${recommended.first.quota} seats',
                        ),
                        LinearProgressIndicator(
                          value:
                              (recommended.first.confirmedCount /
                                      recommended.first.quota!)
                                  .clamp(0.0, 1.0)
                                  .toDouble(),
                        ),
                      ],
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Icon(
                          Icons.arrow_circle_right,
                          size: 36,
                          color: EdmColors.green,
                        ),
                      ),
                    ],
                  ),
                  color: EdmColors.yellow,
                  border: false,
                ),
              ),
              const SizedBox(height: 24),
            ],
            heading('Upcoming events'),
            const SizedBox(height: 12),
            if (items.isEmpty)
              panel(
                const Text(
                  'No matching events. Try changing your search or filters.',
                ),
              ),
            ...items.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () => details(e),
                  borderRadius: BorderRadius.circular(20),
                  child: panel(
                    Row(
                      children: [
                        Container(
                          width: 68,
                          height: 72,
                          decoration: BoxDecoration(
                            color: coreColor(e.core),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            coreIcon(e.core),
                            size: 30,
                            color: e.core == 'Entrepreneurship'
                                ? EdmColors.white
                                : EdmColors.ink,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              EdmPill(e.core, coreColor(e.core)),
                              const SizedBox(height: 6),
                              Text(
                                e.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                '${dateLabel(e.start)} · ${timeLabel(context, e.start)}',
                                style: const TextStyle(
                                  color: EdmColors.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Bookmark',
                          onPressed: () => widget.onBookmark != null
                              ? widget.onBookmark!(context, e)
                              : widget.store.toggleBookmark(e.id),
                          icon: Icon(
                            widget.store.bookmarks.contains(e.id)
                                ? Icons.bookmark
                                : Icons.bookmark_border,
                            color: EdmColors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );

      final saved =
          widget.store.events
              .where(
                (e) =>
                    e.status == published &&
                    e.end.isAfter(DateTime.now()) &&
                    widget.store.bookmarks.contains(e.id),
              )
              .toList()
            ..sort((a, b) => a.start.compareTo(b.start));

      // Planning only. Connect the team's merit tracker when available.
      final planner = SafeArea(
        child: ListView(
          primary: false,
          padding: const EdgeInsets.all(20),
          children: [
            heading('MyCSD planner'),
            const SizedBox(height: 8),
            const Text(
              'Saved upcoming events by core. These counts do not represent earned points.',
            ),
            const SizedBox(height: 16),
            for (final name in edmCores)
              ExpansionTile(
                leading: Icon(coreIcon(name), color: EdmColors.green),
                title: Text(name),
                subtitle: Text(
                  'Saved events: ${saved.where((e) => e.core == name).length}',
                ),
                children: [
                  if (!saved.any((e) => e.core == name))
                    const ListTile(
                      title: Text('No events saved for this core.'),
                    ),
                  for (final e in saved.where((e) => e.core == name))
                    ListTile(
                      title: Text(e.name),
                      subtitle: Text(dateLabel(e.start)),
                      onTap: () => details(e),
                    ),
                ],
              ),
          ],
        ),
      );
      return Scaffold(
        body: IndexedStack(
          index: tab,
          children: [
            discover,
            eventList(saved: true),
            tab == 2 ? const CalendarPage() : const SizedBox.shrink(),
            planner,
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Color(0xFFCBD3CC))),
          ),
          child: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (value) {
              FocusScope.of(context).unfocus();
              if (value == 4) {
                go(context, const StudentProfilePage());
                return;
              }
              setState(() => tab = value);
            },
            backgroundColor: Colors.white,
            indicatorColor: const Color(0xFFE3EFE8),
            elevation: 0,
            height: 72,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home, color: EdmColors.green),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.bookmark_border),
                selectedIcon: Icon(Icons.bookmark, color: EdmColors.green),
                label: 'Saved',
              ),
              const NavigationDestination(
                icon: Icon(Icons.calendar_today_outlined),
                selectedIcon: Icon(
                  Icons.calendar_today,
                  color: EdmColors.green,
                ),
                label: 'Calendar',
              ),
              const NavigationDestination(
                icon: Icon(Icons.emoji_events_outlined),
                selectedIcon: Icon(Icons.emoji_events, color: EdmColors.green),
                label: 'MyCSD',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person, color: EdmColors.green),
                label: 'Profile',
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget dropdown(
  String label,
  String value,
  List<String> items,
  ValueChanged<String> change,
) => DropdownButtonFormField<String>(
  value: value,
  isExpanded: true,
  decoration: InputDecoration(labelText: label),
  items: items
      .map(
        (s) => DropdownMenuItem(
          value: s,
          child: Text(s, overflow: TextOverflow.ellipsis),
        ),
      )
      .toList(),
  onChanged: (s) {
    if (s != null) change(s);
  },
);

class EdmDetailsPage extends StatelessWidget {
  const EdmDetailsPage({
    super.key,
    required this.store,
    required this.event,
    this.onRegister,
    this.onBookmark,
  });
  final EdmDemoStore store;
  final EdmEvent event;
  final EdmEventAction? onRegister, onBookmark;
  Widget tile(IconData icon, String label, String value, Color color) => panel(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          backgroundColor: EdmColors.white,
          radius: 15,
          child: Icon(icon, size: 17, color: EdmColors.ink),
        ),
        const SizedBox(height: 8),
        Text(label),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
      ],
    ),
    color: color,
    border: false,
  );
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (context, _) {
      final e = store.events.firstWhere(
        (x) => x.id == event.id,
        orElse: () => event,
      );
      final rs = e.registrationStatus;
      final canRegister = rs == 'Registration open' || rs == 'Full';
      return Scaffold(
        appBar: AppBar(title: const Text('Event details')),
        body: ListView(
          children: [
            poster(e, height: 200),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      EdmPill(e.core, coreColor(e.core)),
                      EdmPill(
                        e.status == published ? rs : e.status,
                        EdmColors.tint,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    e.name,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Organised by ${e.organiser}',
                    style: const TextStyle(color: EdmColors.muted),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: tile(
                          Icons.calendar_today,
                          'Date',
                          dateLabel(e.start),
                          EdmColors.blue,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: tile(
                          Icons.access_time,
                          'Time',
                          '${timeLabel(context, e.start)} – ${timeLabel(context, e.end)}',
                          EdmColors.pink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: tile(
                          Icons.location_on_outlined,
                          'Venue',
                          e.venue,
                          EdmColors.tint,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: tile(
                          Icons.people_outline,
                          'Seats',
                          !e.registrationRequired
                              ? 'No registration'
                              : e.quota == null
                              ? 'No fixed limit'
                              : '${e.confirmedCount} / ${e.quota} taken',
                          EdmColors.yellow,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  panel(
                    Row(
                      children: [
                        const Icon(
                          Icons.workspace_premium,
                          color: EdmColors.green,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'MyCSD category: ${e.core}\nEstimated points depend on confirmed participation.',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    color: EdmColors.tint,
                    border: false,
                  ),
                  const SizedBox(height: 16),
                  heading('About this event'),
                  const SizedBox(height: 6),
                  Text(e.description),
                  const SizedBox(height: 16),
                  Text('${e.activity} · ${e.level} · ${e.mode}'),
                  Text(
                    e.fee == 0
                        ? 'Free event'
                        : 'Fee: RM ${e.fee.toStringAsFixed(2)}',
                  ),
                  if (e.registrationRequired && e.deadline != null)
                    Text(
                      'Register by ${dateLabel(e.deadline!)} · ${timeLabel(context, e.deadline!)}',
                    ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                OutlinedButton(
                  onPressed: () => onBookmark != null
                      ? onBookmark!(context, e)
                      : store.toggleBookmark(e.id),
                  child: Icon(
                    store.bookmarks.contains(e.id)
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: canRegister
                        ? () {
                            if (onRegister != null) {
                              onRegister!(context, e);
                            } else {
                              tell(
                                context,
                                'Registration is handled by Module 2 (not connected in this demo).',
                              );
                            }
                          }
                        : null,
                    child: Text(
                      rs == 'Full'
                          ? 'View waiting list'
                          : rs == 'Registration open'
                          ? 'Register now'
                          : rs,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class EdmOrganizerPage extends StatefulWidget {
  const EdmOrganizerPage({
    super.key,
    required this.store,
    this.orgaId = 'demo-organiser',
    this.organiser = 'Student Council',
    this.liveProfile = false,
  });
  final bool liveProfile;
  final EdmDemoStore store;
  final String orgaId, organiser;
  @override
  State<EdmOrganizerPage> createState() => _OrganizerState();
}

class _OrganizerState extends State<EdmOrganizerPage> {
  int tab = 0;
  String filter = 'All';
  void create() => go(
    context,
    EdmEventForm(
      store: widget.store,
      orgaId: widget.orgaId,
      organiser: widget.organiser,
    ),
  );

  Widget summary(
    String label,
    String status,
    Color color,
    List<EdmEvent> events,
  ) {
    final n = events.where((e) => status == 'All' || e.status == status).length;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => setState(() {
          tab = 1;
          filter = status;
        }),
        child: panel(
          Column(
            children: [
              heading('$n'),
              Text(label, textAlign: TextAlign.center),
            ],
          ),
          color: color,
          border: false,
        ),
      ),
    );
  }

  Future<void> logout() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'Events and committees created in this demo will be cleared.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    // The awaiting login page handles Supabase sign-out.
    if (mounted && leave == true) Navigator.pop(context);
  }

  Widget participantCard(EdmEvent e) {
    final quota = e.quota;
    final count = e.confirmedCount;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              e.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text('${dateLabel(e.start)} · ${e.status}'),
            const SizedBox(height: 12),
            if (!e.registrationRequired)
              const Text('Registration is not required.')
            else ...[
              Text(
                quota == null
                    ? '$count confirmed · No quota'
                    : '$count of $quota places confirmed',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: EdmColors.green,
                ),
              ),
              if (quota != null && quota > 0) ...[
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (count / quota).clamp(0.0, 1.0).toDouble(),
                ),
              ],
              const SizedBox(height: 6),
              Text('Registration: ${e.registrationStatus}'),
            ],
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => go(
                context,
                EdmOrganizerDetails(store: widget.store, event: e),
              ),
              child: const Text('View event'),
            ),
          ],
        ),
      ),
    );
  }

  Widget eventCard(EdmEvent e) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () =>
                go(context, EdmOrganizerDetails(store: widget.store, event: e)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    EdmPill(e.core, coreColor(e.core)),
                    EdmPill(
                      e.status,
                      e.status == rejected
                          ? EdmColors.pink
                          : e.status == pending
                          ? EdmColors.yellow
                          : EdmColors.tint,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: heading(e.name)),
                    const Icon(Icons.chevron_right),
                  ],
                ),
                Text('${dateLabel(e.start)} · ${timeLabel(context, e.start)}'),
                Text(e.venue),
                const SizedBox(height: 6),
                Text(
                  'Committee members: ${e.committee.length}',
                  style: const TextStyle(color: EdmColors.green),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.store,
    builder: (context, _) {
      final events = widget.store.events
          .where((e) => e.orgaId == widget.orgaId)
          .toList()
          .reversed
          .toList();
      final visible = tab == 0
          ? events.take(3)
          : events.where((e) => filter == 'All' || e.status == filter);
      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(
            [
              'Organiser dashboard',
              'My events',
              'Participants',
              'Profile',
            ][tab],
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            IconButton(
              tooltip: 'Log out',
              onPressed: logout,
              icon: const Icon(Icons.logout_rounded, color: EdmColors.green),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 740),
            child: ListView(
              key: PageStorageKey('organiser-$tab-$filter'),
              padding: const EdgeInsets.all(18),
              children: [
                if (tab == 0) ...[
                  panel(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Welcome back',
                          style: TextStyle(color: EdmColors.tint),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.organiser,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: EdmColors.yellow,
                            foregroundColor: EdmColors.ink,
                          ),
                          onPressed: create,
                          icon: const Icon(Icons.add),
                          label: const Text('Create event'),
                        ),
                      ],
                    ),
                    color: EdmColors.green,
                    border: false,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      summary('Total events', 'All', EdmColors.tint, events),
                      const SizedBox(width: 10),
                      summary('Pending', pending, EdmColors.yellow, events),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      summary('Published', published, EdmColors.blue, events),
                      const SizedBox(width: 10),
                      summary('Rejected', rejected, EdmColors.pink, events),
                    ],
                  ),
                  const SizedBox(height: 16),
                  heading('Recent events'),
                ] else if (tab == 1) ...[
                  FilledButton.icon(
                    onPressed: create,
                    icon: const Icon(Icons.add),
                    label: const Text('Create event'),
                  ),
                  const SizedBox(height: 12),
                  dropdown('Event status', filter, [
                    'All',
                    pending,
                    published,
                    rejected,
                    cancelled,
                  ], (v) => setState(() => filter = v)),
                ] else if (tab == 2) ...[
                  heading('Registration overview'),
                  const SizedBox(height: 8),
                  const Text(
                    'Demo counts only. Participant names, payments and attendance are not connected yet.',
                  ),
                  const SizedBox(height: 16),
                  if (events.isEmpty)
                    panel(
                      const Text(
                        'Create an event to see its registration count here.',
                      ),
                    ),
                  for (final e in events) participantCard(e),
                ] else ...[
                  panel(
                    Column(
                      children: [
                        const CircleAvatar(
                          radius: 32,
                          backgroundColor: EdmColors.green,
                          child: Icon(
                            Icons.business,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        const SizedBox(height: 12),
                        heading(widget.organiser),
                        const Text('Organiser account'),
                        const SizedBox(height: 14),
                        Text('Events this session: ${events.length}'),
                      ],
                    ),
                    color: EdmColors.tint,
                    border: false,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: logout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Log out'),
                  ),
                ],
                const SizedBox(height: 12),
                if (tab < 2) ...[
                  if (visible.isEmpty)
                    panel(
                      Text(
                        events.isEmpty
                            ? 'Create your first event to assign committee members.'
                            : 'No events match this status.',
                      ),
                    ),
                  for (final e in visible) eventCard(e),
                ],
                const Text(
                  'Demo mode · Events and committee assignments last for this session only.',
                  style: TextStyle(color: EdmColors.muted),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          labelBehavior: MediaQuery.sizeOf(context).width < 400
              ? NavigationDestinationLabelBehavior.onlyShowSelected
              : NavigationDestinationLabelBehavior.alwaysShow,
          selectedIndex: tab,
          indicatorColor: EdmColors.tint,
          backgroundColor: Colors.white,
          onDestinationSelected: (v) {
            if (v == 3 && widget.liveProfile) {
              go(context, const OrganiserProfilePage());
              return;
            }
            setState(() {
              tab = v;
              filter = 'All';
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_outlined),
              label: 'My Events',
            ),
            NavigationDestination(
              icon: Icon(Icons.groups_outlined),
              label: 'Participants',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ],
        ),
      );
    },
  );
}

class EdmOrganizerDetails extends StatelessWidget {
  const EdmOrganizerDetails({
    super.key,
    required this.store,
    required this.event,
  });
  final EdmDemoStore store;
  final EdmEvent event;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (context, _) {
      final e = store.events.firstWhere(
        (x) => x.id == event.id,
        orElse: () => event,
      );
      final editable =
          e.status == pending || e.status == rejected || e.status == published;
      return Scaffold(
        appBar: AppBar(title: const Text('Manage event')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: poster(e),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                EdmPill(e.core, coreColor(e.core)),
                EdmPill(
                  e.status,
                  e.status == rejected ? EdmColors.pink : EdmColors.tint,
                ),
              ],
            ),
            const SizedBox(height: 12),
            heading(e.name),
            Text('${dateLabel(e.start)} · ${e.venue}'),
            const SizedBox(height: 16),
            panel(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  heading('Verification'),
                  const SizedBox(height: 8),
                  Text('Approval code: ${e.approvalCode}'),
                  Text('Status: ${e.status}'),
                  if (e.rejectionReason != null)
                    Text('Reason: ${e.rejectionReason}'),
                ],
              ),
              color: EdmColors.tint,
              border: false,
            ),
            const SizedBox(height: 16),
            Text(e.description),
            const SizedBox(height: 12),
            Text(
              e.registrationRequired
                  ? 'Registration required · ${e.quota == null ? 'Unlimited quota' : '${e.quota} seats'}'
                  : 'No registration required',
            ),
            const SizedBox(height: 20),
            heading('Event committee (${e.committee.length})'),
            _roster(e.committee),
            const SizedBox(height: 16),
            if (editable)
              FilledButton.icon(
                onPressed: () => go(
                  context,
                  EdmEventForm(
                    store: store,
                    orgaId: e.orgaId,
                    organiser: e.organiser,
                    existing: e,
                  ),
                ),
                icon: const Icon(Icons.edit_outlined),
                label: Text(
                  e.status == rejected ? 'Edit and resubmit' : 'Edit event',
                ),
              ),
            if (editable) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () async {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Cancel this event?'),
                      content: const Text(
                        'Students will no longer be able to register.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Keep event'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Cancel event'),
                        ),
                      ],
                    ),
                  );
                  if (yes == true) store.cancel(e);
                },
                child: const Text('Cancel event'),
              ),
            ],
          ],
        ),
      );
    },
  );
}

class EdmEventForm extends StatefulWidget {
  const EdmEventForm({
    super.key,
    required this.store,
    required this.orgaId,
    required this.organiser,
    this.existing,
  });
  final EdmDemoStore store;
  final String orgaId, organiser;
  final EdmEvent? existing;
  @override
  State<EdmEventForm> createState() => _EdmEventFormState();
}

class _EdmEventFormState extends State<EdmEventForm> {
  final members = <EdmMember>[];

  Future<void> editMember([int? index]) async {
    final old = index == null ? null : members[index];
    var number = old?.matric ?? '';
    String? position = old?.position;
    final form = GlobalKey<FormState>();
    final result = await showDialog<EdmMember>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (ctx, refresh) {
          return AlertDialog(
            scrollable: true,
            title: Text(old == null ? 'Add committee member' : 'Edit member'),
            content: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  TextFormField(
                    initialValue: number,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Matric number',
                    ),
                    onChanged: (v) => refresh(() => number = v),
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (v) {
                      if (v == null || v.isEmpty)
                        return 'Enter a matric number.';
                      for (var i = 0; i < members.length; i++) {
                        if (i != index && members[i].matric == v)
                          return 'Already assigned.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: position,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Committee position',
                    ),
                    items: [
                      for (final role in _positions)
                        DropdownMenuItem(
                          value: role,
                          child: Text(role, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) => refresh(() => position = v),
                    validator: (v) => v == null ? 'Select a position.' : null,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  if (!form.currentState!.validate()) return;
                  Navigator.pop(dialog, EdmMember(number, position!));
                },
                child: Text(old == null ? 'Add member' : 'Save changes'),
              ),
            ],
          );
        },
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      if (index == null) {
        members.add(result);
      } else {
        members[index] = result;
      }
    });
  }

  final key = GlobalKey<FormState>();
  late final TextEditingController name, description, venue, fee, quota, code;
  late String core, activity, level, mode;
  late bool requiredReg, limited;
  DateTime? start, end, regStart, deadline;
  Uint8List? image;
  String? imageUrl;
  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) members.addAll(e.committee);
    name = TextEditingController(text: e?.name);
    description = TextEditingController(text: e?.description);
    venue = TextEditingController(text: e?.venue);
    fee = TextEditingController(text: e?.fee.toStringAsFixed(2) ?? '0');
    quota = TextEditingController(text: e?.quota?.toString() ?? '');
    code = TextEditingController(text: e?.approvalCode);
    core = e?.core ?? edmCores.first;
    activity = e?.activity ?? edmActivities.first;
    level = e?.level ?? 'University';
    mode = e?.mode ?? 'Physical';
    requiredReg = e?.registrationRequired ?? true;
    limited = e == null || e.quota != null;
    start = e?.start;
    end = e?.end;
    regStart = e?.registrationStart;
    deadline = e?.deadline;
    image = e?.poster;
    imageUrl = e?.posterUrl;
  }

  @override
  void dispose() {
    for (final c in [name, description, venue, fee, quota, code]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget field(
    String label,
    TextEditingController controller, {
    String? hint,
    int lines = 1,
    TextInputType? type,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          maxLines: lines,
          keyboardType: type,
          decoration: InputDecoration(hintText: hint),
          validator:
              validator ??
              (v) => v == null || v.trim().isEmpty ? 'Required' : null,
        ),
      ],
    ),
  );
  Future<void> pickPoster() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1400,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        image = bytes;
        imageUrl = null;
      });
    } catch (_) {
      if (mounted) tell(context, 'Unable to select image. Please try again.');
    }
  }

  Future<void> pickDateTime(DateTime? value, ValueChanged<DateTime> set) async {
    final d = await showDatePicker(
      context: context,
      initialDate: value ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: value == null
          ? const TimeOfDay(hour: 9, minute: 0)
          : TimeOfDay.fromDateTime(value),
    );
    if (t == null || !mounted) return;
    setState(() => set(DateTime(d.year, d.month, d.day, t.hour, t.minute)));
  }

  Widget dateField(String label, DateTime? value, ValueChanged<DateTime> set) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => pickDateTime(value, set),
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text(
                  value == null
                      ? 'Select date and time'
                      : '${dateLabel(value)} · ${timeLabel(context, value)}',
                ),
              ),
            ),
          ],
        ),
      );
  void submit() {
    if (members.isEmpty) {
      tell(
        context,
        'Add at least one event committee member before submitting.',
      );
      return;
    }
    if (!key.currentState!.validate()) return;
    if (start == null || end == null || !end!.isAfter(start!)) {
      tell(context, 'Select a valid event start and end date.');
      return;
    }
    if (!start!.isAfter(DateTime.now())) {
      tell(context, 'The event must start in the future.');
      return;
    }
    if (requiredReg &&
        (deadline == null ||
            deadline!.isAfter(start!) ||
            !deadline!.isAfter(DateTime.now()) ||
            (regStart != null && !deadline!.isAfter(regStart!)))) {
      tell(
        context,
        'Choose a future registration deadline before the event and after registration opens.',
      );
      return;
    }
    if (requiredReg &&
        limited &&
        widget.existing != null &&
        int.parse(quota.text.trim()) < widget.existing!.confirmedCount) {
      tell(context, 'Quota cannot be below confirmed registrations.');
      return;
    }
    if (widget.store.duplicateCode(code.text.trim(), widget.existing?.id)) {
      tell(context, 'This approval code is already used by another event.');
      return;
    }
    final e = EdmEvent(
      committee: List<EdmMember>.unmodifiable(members),
      id:
          widget.existing?.id ??
          'local-${DateTime.now().microsecondsSinceEpoch}',
      orgaId: widget.orgaId,
      organiser: widget.organiser,
      name: name.text.trim(),
      description: description.text.trim(),
      core: core,
      activity: activity,
      level: level,
      mode: mode,
      venue: venue.text.trim(),
      start: start!,
      end: end!,
      approvalCode: code.text.trim(),
      status: pending,
      fee: double.parse(fee.text.trim()),
      registrationRequired: requiredReg,
      quota: requiredReg && limited ? int.parse(quota.text.trim()) : null,
      registrationStart: requiredReg ? regStart : null,
      deadline: requiredReg ? deadline : null,
      poster: image,
      posterUrl: imageUrl,
      confirmedCount: widget.existing?.confirmedCount ?? 0,
    );
    widget.store.save(e);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.existing == null ? 'Create event' : 'Edit event'),
      actions: const [
        Padding(
          padding: EdgeInsets.only(right: 16),
          child: EdmPill('Organiser', EdmColors.yellow),
        ),
      ],
    ),
    body: Form(
      key: key,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          field('Event title', name, hint: 'Campus Leadership Workshop'),
          field('Description', description, lines: 3),
          const Text('Poster', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 7),
          InkWell(
            onTap: pickPoster,
            borderRadius: BorderRadius.circular(20),
            child: panel(
              image != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        image!,
                        height: 130,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    )
                  : const SizedBox(
                      height: 72,
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.upload_outlined, color: EdmColors.green),
                            SizedBox(width: 8),
                            Text(
                              'Upload event poster',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
              color: EdmColors.tint,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'MyCSD core (select one)',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 7),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: edmCores
                .map(
                  (s) => ChoiceChip(
                    label: Text(s),
                    selected: core == s,
                    selectedColor: coreColor(s),
                    labelStyle: TextStyle(
                      color: core == s && s == 'Entrepreneurship'
                          ? EdmColors.white
                          : EdmColors.ink,
                    ),
                    onSelected: (_) => setState(() => core = s),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 18),
          dropdown(
            'Activity type',
            activity,
            edmActivities,
            (v) => setState(() => activity = v),
          ),
          const SizedBox(height: 12),
          dropdown(
            'Event level',
            level,
            edmLevels,
            (v) => setState(() => level = v),
          ),
          const SizedBox(height: 12),
          dropdown(
            'Event mode',
            mode,
            edmModes,
            (v) => setState(() => mode = v),
          ),
          const SizedBox(height: 16),
          dateField('Event starts', start, (v) => start = v),
          dateField('Event ends', end, (v) => end = v),
          field('Venue / online meeting information', venue),
          field(
            'Event fee (RM)',
            fee,
            type: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) {
              final n = double.tryParse(v ?? '');
              return n == null || !n.isFinite || n < 0
                  ? 'Enter a valid non-negative fee'
                  : null;
            },
          ),
          heading('Registration settings'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Registration required'),
            value: requiredReg,
            onChanged: (v) => setState(() => requiredReg = v),
          ),
          if (requiredReg) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Limited participant quota'),
              subtitle: const Text('Turn off for unlimited registrations'),
              value: limited,
              onChanged: (v) => setState(() => limited = v),
            ),
            if (limited)
              field(
                'Participant quota',
                quota,
                type: TextInputType.number,
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  return n == null || n <= 0 ? 'Enter a positive number' : null;
                },
              ),
            dateField(
              'Registration opens (optional)',
              regStart,
              (v) => regStart = v,
            ),
            dateField('Register by', deadline, (v) => deadline = v),
          ],
          const SizedBox(height: 16),
          heading('Event committee (${members.length})'),
          const SizedBox(height: 6),
          const Text(
            'Assign at least one student. Matric numbers are not yet verified.',
          ),
          _roster(
            members,
            edit: (i) => editMember(i),
            remove: (i) => setState(() {
              members.removeAt(i);
            }),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => editMember(),
            icon: const Icon(Icons.person_add_outlined),
            label: const Text('Add committee member'),
          ),
          const SizedBox(height: 22),
          heading('University approval'),
          const SizedBox(height: 8),
          field('Approval code', code, hint: 'Enter university-issued code'),
          panel(
            const Text(
              'Your event will remain unpublished until an administrator reviews the code. In this demo, editing an event also sends it back for review.',
            ),
            color: EdmColors.tint,
            border: false,
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: submit,
          child: const Text('Submit for verification'),
        ),
      ),
    ),
  );
}

class EdmAdminPage extends StatelessWidget {
  const EdmAdminPage({super.key, required this.store});
  final EdmDemoStore store;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (context, _) {
      final items = store.events.where((e) => e.status == pending).toList();
      return Scaffold(
        appBar: AppBar(title: const Text('Event verification')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            heading('Pending submissions'),
            const SizedBox(height: 5),
            Text('${items.length} awaiting review'),
            const SizedBox(height: 16),
            if (items.isEmpty)
              panel(const Text('No submissions waiting for review.')),
            ...items.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () =>
                      go(context, EdmAdminReview(store: store, event: e)),
                  child: panel(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const EdmPill(pending, EdmColors.yellow),
                        const SizedBox(height: 8),
                        heading(e.name),
                        Text(e.organiser),
                        Text(dateLabel(e.start)),
                        const Align(
                          alignment: Alignment.centerRight,
                          child: Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class EdmAdminReview extends StatefulWidget {
  const EdmAdminReview({super.key, required this.store, required this.event});
  final EdmDemoStore store;
  final EdmEvent event;
  @override
  State<EdmAdminReview> createState() => _EdmAdminReviewState();
}

class _EdmAdminReviewState extends State<EdmAdminReview> {
  bool checked = false;
  final reason = TextEditingController();
  @override
  void dispose() {
    reason.dispose();
    super.dispose();
  }

  Future<void> reject() async {
    reason.clear();
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject submission'),
        content: TextField(
          controller: reason,
          decoration: const InputDecoration(labelText: 'Reason for rejection'),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Back'),
          ),
          TextButton(
            onPressed: () {
              if (reason.text.trim().isEmpty) {
                return;
              }
              Navigator.pop(ctx, reason.text.trim());
            },
            child: const Text('Reject'),
          ),
        ],
      ),
    );
    if (value != null && mounted) {
      widget.store.decide(widget.event, false, reason: value);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    return Scaffold(
      appBar: AppBar(title: const Text('Review submission')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(20), child: poster(e)),
          const SizedBox(height: 16),
          const EdmPill(pending, EdmColors.yellow),
          const SizedBox(height: 10),
          heading(e.name),
          Text('Organised by ${e.organiser}'),
          const SizedBox(height: 14),
          Text(e.description),
          Text('${dateLabel(e.start)} · ${e.venue}'),
          Text('${e.core} · ${e.activity} · ${e.level} · ${e.mode}'),
          const SizedBox(height: 16),
          panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                heading('Approval code'),
                const SizedBox(height: 8),
                SelectableText(
                  e.approvalCode,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: e.approvalCode));
                    tell(context, 'Code copied');
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy code'),
                ),
                const Text(
                  'Check the code and event details using the authorized university source. This demo does not connect to BHEPA.',
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'I have verified the code and event details',
                  ),
                  value: checked,
                  onChanged: (v) => setState(() => checked = v ?? false),
                ),
              ],
            ),
            color: EdmColors.tint,
            border: false,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: checked
                ? () {
                    widget.store.decide(e, true);
                    Navigator.pop(context);
                  }
                : null,
            child: const Text('Approve and publish'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: reject,
            child: const Text('Reject submission'),
          ),
        ],
      ),
    );
  }
}

// Demo-only entry point. Replace role selection with the group's actual auth routing.
class EdmDemoHome extends StatefulWidget {
  const EdmDemoHome({super.key});
  @override
  State<EdmDemoHome> createState() => _EdmDemoHomeState();
}

class _EdmDemoHomeState extends State<EdmDemoHome> {
  final store = EdmDemoStore();
  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('MyCSD · EDM preview')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading('Campus Bloom'),
              const SizedBox(height: 8),
              const Text(
                'UI demo · sample data only. Select a role to preview its screens.',
              ),
            ],
          ),
          color: EdmColors.yellow,
          border: false,
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: () => go(
            context,
            EdmDiscoverPage(store: store, recommendedIds: const ['E001']),
          ),
          icon: const Icon(Icons.explore_outlined),
          label: const Text('Student · Discover'),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => go(context, EdmOrganizerPage(store: store)),
          icon: const Icon(Icons.event_outlined),
          label: const Text('Organiser · My events'),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => go(context, EdmAdminPage(store: store)),
          icon: const Icon(Icons.verified_user_outlined),
          label: const Text('Admin · Verify events'),
        ),
        const SizedBox(height: 20),
        const Text(
          'Changes are shared between demo screens until the app restarts. Registration, authentication and official verification are not connected.',
        ),
      ],
    ),
  );
}
