import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:mobile/src/services/recommendation_service.dart';
import 'package:mobile/src/services/recommendation_refresh.dart';

// Live recommendations for the signed-in student.
class RecommendationSection extends StatefulWidget {
  const RecommendationSection({super.key});

  @override
  State<RecommendationSection> createState() => _RecommendationSectionState();
}

class _RecommendationSectionState extends State<RecommendationSection> {
  final service = RecommendationService();
  late Future<List<Map<String, dynamic>>> recommendations;

  static const green = Color(0xFF38755B);
  static const yellow = Color(0xFFF8DF89);
  static const ink = Color(0xFF1F3A2E);
  static const tint = Color(0xFFE3EFE8);

  @override
  void initState() {
    super.initState();
    recommendations = service.getRecommendations();

    RecommendationRefresh.instance.addListener(onPreferencesSaved);
  }

  void onPreferencesSaved() {
    if (!mounted) return;

    debugPrint('Preferences saved: refreshing recommendations');
    reload();
  }

  void reload() {
    if (!mounted) return;

    setState(() {
      recommendations = service.getRecommendations();
    });
  }

  @override
  void dispose() {
    RecommendationRefresh.instance.removeListener(onPreferencesSaved);
    super.dispose();
  }

  String field(Map<String, dynamic> event, String key) {
    return event[key]?.toString().trim() ?? '';
  }

  // MyCSD colours follow the group's existing palette, with purple
  // for Intellectual and peach for Communication.
  Color coreColor(String core) {
    switch (core.trim().toLowerCase()) {
      case 'intellectual':
        return const Color(0xFFD8C9EE);
      case 'community service':
      case 'volunteerism':
        return const Color(0xFFF4C4D4);
      case 'sports':
        return const Color(0xFFBFDDF2);
      case 'communication':
        return const Color(0xFFFFD2B5);
      case 'entrepreneurship':
        return green;
      case 'culture':
        return tint;
      case 'leadership':
        return const Color(0xFFFFF4C9);
      default:
        return tint;
    }
  }

  Widget coreBadge(String core) {
    final background = coreColor(core);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ink.withValues(alpha: 0.12)),
      ),
      child: Text(
        core,
        style: TextStyle(
          color: background == green ? Colors.white : ink,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  String formatDate(BuildContext context, String value) {
    final date = DateTime.tryParse(value)?.toLocal();
    if (date == null) return 'Date unavailable';
    final day = MaterialLocalizations.of(context).formatMediumDate(date);
    final time = TimeOfDay.fromDateTime(date).format(context);
    return '$day · $time';
  }

  String eventDate(BuildContext context, Map<String, dynamic> event) {
    final start = DateTime.tryParse(field(event, 'start_at'))?.toLocal();
    final end = DateTime.tryParse(field(event, 'end_at'))?.toLocal();

    if (start == null) return 'Date unavailable';
    final startText = formatDate(context, field(event, 'start_at'));
    if (end == null) return startText;

    final endTime = TimeOfDay.fromDateTime(end).format(context);
    if (DateUtils.isSameDay(start, end)) {
      return '$startText – $endTime';
    }
    return '$startText – ${formatDate(context, field(event, 'end_at'))}';
  }

  String feeLabel(Map<String, dynamic> event) {
    final fee = double.tryParse(field(event, 'event_fee'));
    if (fee == null) return 'Fee unavailable';
    return fee == 0 ? 'Free' : 'RM ${fee.toStringAsFixed(2)}';
  }

  String matchScore(Map<String, dynamic> event) {
    final score = double.tryParse(field(event, 'similarity_score'));
    if (score == null || !score.isFinite) return 'Match unavailable';
    return '${(score.clamp(0.0, 1.0) * 100).round()}% match';
  }

  // Convert matching attributes into readable labels; do not show UUIDs.
  List<String> matchReasons(Map<String, dynamic> event) {
    final raw = event['matched_preferences'];
    if (raw is! List) return const [];

    final reasons = <String>{};
    for (final item in raw) {
      final value = item.toString();
      final separator = value.indexOf(':');
      if (separator < 0) continue;

      final category = value.substring(0, separator);
      final option = value.substring(separator + 1);
      if (option.isEmpty) continue;

      if (category == 'organiser') {
        reasons.add('Preferred organiser');
      } else if (['activity', 'core', 'level', 'time', 'day', 'mode']
          .contains(category)) {
        reasons.add(option[0].toUpperCase() + option.substring(1));
      }
    }
    return reasons.toList();
  }

  Widget infoLine(IconData icon, String value, {int? maxLines}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: green),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              maxLines: maxLines,
              overflow: maxLines == null ? TextOverflow.visible : TextOverflow.ellipsis,
              style: const TextStyle(color: ink, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  void showRecommendation(
    BuildContext pageContext,
    Map<String, dynamic> event,
  ) {
    final reasons = matchReasons(event);
    final name = field(event, 'event_name');
    final core = field(event, 'core_name');
    final organiser = field(event, 'organiser_name');
    final venue = field(event, 'venue');
    final mode = field(event, 'mode');
    final description = field(event, 'event_desc');
    final activity = field(event, 'activity_name');
    final level = field(event, 'level_name');
    final deadline = field(event, 'registration_deadline');

    showModalBottomSheet<void>(
      context: pageContext,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (core.isNotEmpty) coreBadge(core),
                  Text(
                    matchScore(event),
                    style: const TextStyle(
                      color: green,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                name.isEmpty ? 'Campus event' : name,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              const SizedBox(height: 12),
              if (organiser.isNotEmpty)
                infoLine(Icons.business_outlined, organiser),
              infoLine(Icons.calendar_today_outlined, eventDate(sheetContext, event)),
              if (venue.isNotEmpty)
                infoLine(Icons.location_on_outlined, venue),
              if (mode.isNotEmpty)
                infoLine(Icons.devices_outlined, mode),
              infoLine(Icons.payments_outlined, feeLabel(event)),
              if (activity.isNotEmpty)
                infoLine(Icons.category_outlined, activity),
              if (level.isNotEmpty)
                infoLine(Icons.flag_outlined, level),
              if (event['registration_required'] == false)
                const Text('Registration is not required.')
              else if (deadline.isNotEmpty)
                Text('Register by ${formatDate(sheetContext, deadline)}'),
              if (description.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'About this event',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(description),
              ],
              if (reasons.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Matching preferences',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: reasons.map((reason) => Chip(label: Text(reason))).toList(),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Flexible height so long event names and venues fit mobile screens.
  Widget recommendationCard(
    BuildContext pageContext,
    Map<String, dynamic> event,
  ) {
    final name = field(event, 'event_name');
    final core = field(event, 'core_name');
    final organiser = field(event, 'organiser_name');
    final venue = field(event, 'venue');
    final mode = field(event, 'mode');

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: yellow,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showRecommendation(pageContext, event),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: core.isEmpty
                          ? const SizedBox.shrink()
                          : coreBadge(core),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.auto_awesome, size: 14, color: green),
                        const SizedBox(width: 4),
                        Text(
                          matchScore(event),
                          style: const TextStyle(
                            color: green,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                name.isEmpty ? 'Campus event' : name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: ink,
                  height: 1.2,
                ),
              ),
              if (organiser.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  organiser,
                  style: const TextStyle(color: ink, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 12),
              infoLine(Icons.calendar_today_outlined, eventDate(pageContext, event), maxLines: 2),
              if (venue.isNotEmpty)
                infoLine(Icons.location_on_outlined, venue, maxLines: 2),
              if (mode.isNotEmpty)
                infoLine(Icons.devices_outlined, mode, maxLines: 1),
              const Spacer(),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      feeLabel(event),
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: green,
                    child: Icon(Icons.chevron_right, color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Show every ranked recommendation as a horizontal, swipeable card.
  Widget recommendationList(List<Map<String, dynamic>> events) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;
        // Leave a small glimpse of the next card on ordinary phone widths.
        final cardWidth = available < 240
            ? available
            : (available < 358 ? available - 14 : 340.0);

        return ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            dragDevices: const {
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
              PointerDeviceKind.trackpad,
              PointerDeviceKind.stylus,
            },
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < events.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    SizedBox(
                      width: cardWidth,
                      child: recommendationCard(context, events[i]),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: recommendations,
      builder: (context, snapshot) {
        final loading = snapshot.connectionState == ConnectionState.waiting;
        final events = snapshot.data ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome, color: green, size: 17),
                const SizedBox(width: 7),
                const Expanded(
                  child: Text(
                    'Recommended for you',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh recommendations',
                  onPressed: loading ? null : reload,
                  icon: const Icon(Icons.refresh, color: green, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (loading)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (snapshot.hasError)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Unable to load recommendations.'),
                      Text(snapshot.error.toString()),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: reload,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              )
            else if (events.isEmpty)
              const Text('No matching events yet. Try updating your preferences.')
            else
              recommendationList(events),
          ],
        );
      },
    );
  }
}