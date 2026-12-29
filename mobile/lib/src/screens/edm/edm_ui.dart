import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/src/screens/profile/student_profile.dart';
import 'package:mobile/src/screens/profile/organiser_profile.dart';
import 'package:mobile/src/screens/recommendation/recommendation_section.dart';
import '../calendar/calendar_page.dart';

// Colours from the group's original design.
class EdmColors {
  static const green = Color(0xFF38755B), yellow = Color(0xFFF8DF89),
      blue = Color(0xFFBFDDF2), pink = Color(0xFFF4C4D4),
      white = Color(0xFFFAFAF7), ink = Color(0xFF1F3A2E),
      muted = Color(0xFF5B6F66), tint = Color(0xFFE3EFE8),
      border = Color(0xFFCBD3CC);
}

ThemeData edmTheme() {
  final base = ThemeData(useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: EdmColors.green,
      primary: EdmColors.green, surface: EdmColors.white, onSurface: EdmColors.ink),
    scaffoldBackgroundColor: EdmColors.white);
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  return base.copyWith(
    textTheme: base.textTheme.apply(
  bodyColor: EdmColors.ink,
  displayColor: EdmColors.ink,
  ),
    appBarTheme: const AppBarTheme(backgroundColor: EdmColors.white,
      foregroundColor: EdmColors.ink, surfaceTintColor: Colors.transparent),
    inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: EdmColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: EdmColors.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: EdmColors.border))),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
      backgroundColor: EdmColors.green, foregroundColor: EdmColors.white,
      minimumSize: const Size(0, 54), shape: shape,
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800))),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
      foregroundColor: EdmColors.green, minimumSize: const Size(0, 48), shape: shape)));
}

const edmCores = ['Leadership', 'Volunteerism', 'Sports', 'Culture', 'Entrepreneurship'];
const edmActivities = ['Workshop', 'Competition', 'Seminar', 'Festival', 'Volunteer programme', 'Other'];
const edmLevels = ['School', 'University', 'National', 'International'];
const edmModes = ['Physical', 'Online', 'Hybrid'];
const pending = 'Pending Verification', published = 'Published', rejected = 'Rejected', cancelled = 'Cancelled';
Color coreColor(String core) => switch(core) {
  'Leadership' => EdmColors.yellow, 'Volunteerism' => EdmColors.pink,
  'Sports' => EdmColors.blue, 'Entrepreneurship' => EdmColors.green,
  _ => EdmColors.tint,
};
IconData coreIcon(String core) => switch(core) {
  'Leadership' => Icons.workspace_premium_outlined,
  'Volunteerism' => Icons.people_outline, 'Sports' => Icons.emoji_events_outlined,
  'Culture' => Icons.palette_outlined, _ => Icons.lightbulb_outline,
};
String dateLabel(DateTime d) => '${d.day} ${const ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][d.month-1]} ${d.year}';
String timeLabel(BuildContext c, DateTime d) => TimeOfDay.fromDateTime(d).format(c);
void tell(BuildContext context, String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
Future<T?> go<T>(BuildContext context, Widget page) => Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));

// Local demo model; replace with your team's Supabase EVENT model later.
const _positions = [
  'Director', 'Vice Director', 'Secretary', 'Assistant Secretary',
  'Treasurer', 'Assistant Treasurer', 'Head of Department', 'Committee Member',
];

class EdmMember {
  const EdmMember(this.matric, this.position);
  final String matric, position;
}

Widget _roster(List<EdmMember> members, {
  void Function(int)? edit, void Function(int)? remove,
}) => Column(children: [
  for (int i = 0; i < members.length; i++)
    Padding(
      padding: const EdgeInsets.only(top: 8),
      child: panel(Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(members[i].position, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text('Matric number: ${members[i].matric}'),
        ])),
        if (edit != null) IconButton(tooltip: 'Edit member',
          onPressed: () => edit(i), icon: const Icon(Icons.edit_outlined)),
        if (remove != null) IconButton(tooltip: 'Remove member',
          onPressed: () => remove(i), icon: const Icon(Icons.delete_outline)),
      ]), color: EdmColors.tint, border: false),
    ),
]);

class EdmEvent {
  EdmEvent({required this.id, required this.orgaId, required this.organiser,
    required this.name, required this.description, required this.core, required this.activity,
    required this.level, required this.mode, required this.venue, required this.start,
    required this.end, required this.approvalCode, required this.status,
    this.fee = 0, this.registrationRequired = true, this.quota, this.registrationStart,
    this.deadline, this.poster, this.posterUrl, this.rejectionReason, this.confirmedCount = 0, this.committee = const []});
  final List<EdmMember> committee;
  final String id, orgaId, organiser, name, description, core, activity, level, mode, venue, approvalCode;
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
    if (registrationStart != null && now.isBefore(registrationStart!)) return 'Not yet open';
    if (deadline != null && !now.isBefore(deadline!)) return 'Closed';
    if (quota != null && confirmedCount >= quota!) return 'Full';
    return 'Registration open';
  }
}

class EdmDemoStore extends ChangeNotifier {
  EdmDemoStore() {
    final base = DateTime.now().add(const Duration(days: 7));
    DateTime at(int day, int hour) => DateTime(base.year,base.month,base.day+day,hour);
    EdmEvent sample(String id, String name, String core, String venue, int day, int? quota, int count, {String status = published}) => EdmEvent(
      id: id, orgaId: 'demo-organiser', organiser: 'Student Council', name: name,
      description: 'A campus activity to develop practical skills and connect with other students.',
      core: core, activity: core == 'Sports' ? 'Competition' : 'Workshop', level: 'University',
      mode: 'Physical', venue: venue, start: at(day,9), end: at(day,13),
      deadline: at(day-1,18), approvalCode: 'SAMPLE-$id', status: status, quota: quota, confirmedCount: count);
    events.addAll([
      sample('E001','Campus Leadership Workshop','Leadership','Dewan Utama',0,60,42),
      sample('E002','Beach Clean-Up Day','Volunteerism','USM Main Campus',2,null,18),
      sample('E003','Desasiswa Futsal Cup','Sports','USM Sports Complex',4,40,40),
      sample('E004','Campus Culture Day','Culture','Dewan Budaya',6,100,0,status: pending),
    ]);
  }
  final List<EdmEvent> events = [];
  final Set<String> bookmarks = {};
  void toggleBookmark(String id) { if (!bookmarks.add(id)) bookmarks.remove(id); notifyListeners(); }
    void setBookmarks(Set<String> ids) {
    bookmarks
      ..clear()
      ..addAll(ids);
    notifyListeners();
  }

  void setBookmarkStatus(String id, bool isBookmarked) {
    if (isBookmarked) {
      bookmarks.add(id);
    } else {
      bookmarks.remove(id);
    }
    notifyListeners();
  }
  bool duplicateCode(String code, String? exceptId) => events.any((e) => e.id != exceptId && e.approvalCode.toUpperCase() == code.toUpperCase());
  void save(EdmEvent event) {
    final i = events.indexWhere((e) => e.id == event.id);
    if (i < 0) { events.add(event); } else { events[i] = event; }
    notifyListeners();
  }
  void decide(EdmEvent e, bool approve, {String? reason}) {
    if (e.status != pending) return;
    e.status = approve ? published : rejected; e.rejectionReason = approve ? null : reason; notifyListeners();
  }
  void cancel(EdmEvent e) { e.status = cancelled; notifyListeners(); }
}

typedef EdmEventAction = void Function(BuildContext context, EdmEvent event);

class EdmPill extends StatelessWidget {
  const EdmPill(this.text, this.color, {super.key});
  final String text; final Color color;
  @override Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12,vertical: 7),
    decoration: BoxDecoration(color: color,borderRadius: BorderRadius.circular(30)),
    child: Text(text,style: TextStyle(fontSize: 12,fontWeight: FontWeight.w700,
      color: color == EdmColors.green ? EdmColors.white : EdmColors.ink)));
}
Widget heading(String text) => Text(text,style: const TextStyle(fontSize: 20,fontWeight: FontWeight.w800));
Widget panel(Widget child, {Color color = EdmColors.white, bool border = true}) => Container(
  padding: const EdgeInsets.all(16),decoration: BoxDecoration(color: color,
    borderRadius: BorderRadius.circular(20),border: border ? Border.all(color: EdmColors.border) : null),child: child);
Widget poster(EdmEvent e, {double height = 180}) => Container(height: height,width: double.infinity,
  color: coreColor(e.core),child: e.poster != null ? Image.memory(e.poster!,fit: BoxFit.cover)
  : e.posterUrl != null && e.posterUrl!.isNotEmpty ? Image.network(e.posterUrl!,fit: BoxFit.cover,
      errorBuilder: (_,__,___) => const Center(child: Text('Poster unavailable')))
  : Center(child: Column(mainAxisSize: MainAxisSize.min,children: [Icon(coreIcon(e.core),size: 40),const SizedBox(height: 8),const Text('Event poster')])));


// A comfortable reading width on desktop, with normal scrolling on phones.
Widget _edmPage(List<Widget> children, {Key? key, double width=1080}) =>
  Align(alignment: Alignment.topCenter,
    child: ConstrainedBox(constraints: BoxConstraints(maxWidth: width),
      child: ListView(key:key, primary:false,
        padding:const EdgeInsets.fromLTRB(20,20,20,28),children:children)));

Widget _edmMeta(IconData icon, String value) => Row(
  crossAxisAlignment:CrossAxisAlignment.start,
  children:[
    Icon(icon,size:17,color:EdmColors.muted),
    const SizedBox(width:7),
    Expanded(child:Text(value,style:const TextStyle(color:EdmColors.muted,fontSize:13))),
  ],
);

Color _statusColor(String status) {
  if(status==published || status=='Registration open') return EdmColors.tint;
  if(status==pending || status=='Not yet open') return EdmColors.yellow;
  if(status==rejected || status==cancelled || status=='Full') return EdmColors.pink;
  return const Color(0xFFE8EAE8);
}

Widget _emptyState(IconData icon,String title,String message,{Widget? action}) =>
  panel(Column(children:[
    Container(width:58,height:58,decoration:BoxDecoration(
      color:EdmColors.tint,borderRadius:BorderRadius.circular(18)),
      child:Icon(icon,color:EdmColors.green,size:28)),
    const SizedBox(height:12),
    Text(title,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w800),
      textAlign:TextAlign.center),
    const SizedBox(height:6),
    Text(message,style:const TextStyle(color:EdmColors.muted),textAlign:TextAlign.center),
    if(action!=null)...[const SizedBox(height:14),action],
  ]));

Widget _sectionHeader(IconData icon,String title,{String? description}) =>
  Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Container(width:40,height:40,decoration:BoxDecoration(
      color:EdmColors.tint,borderRadius:BorderRadius.circular(12)),
      child:Icon(icon,color:EdmColors.green,size:22)),
    const SizedBox(width:12),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      heading(title),
      if(description!=null)...[const SizedBox(height:2),
        Text(description,style:const TextStyle(color:EdmColors.muted,fontSize:13))],
    ])),
  ]);

Widget _eventThumbnail(EdmEvent e) => ClipRRect(
  borderRadius:BorderRadius.circular(15),
  child: SizedBox(width:62,height:72,child:
    e.poster!=null?Image.memory(e.poster!,fit:BoxFit.cover,
      errorBuilder:(_,__,___)=>_eventIcon(e)):
    e.posterUrl!=null && e.posterUrl!.isNotEmpty?Image.network(e.posterUrl!,fit:BoxFit.cover,
      errorBuilder:(_,__,___)=>_eventIcon(e)):_eventIcon(e)),
);

Widget _eventIcon(EdmEvent e) => ColoredBox(color:coreColor(e.core),
  child:Icon(coreIcon(e.core),size:28,
    color: e.core=='Entrepreneurship'?EdmColors.white:EdmColors.ink));

class EdmDiscoverPage extends StatefulWidget {
  const EdmDiscoverPage({super.key,required this.store,this.studentName='Aisha',this.recommendedIds=const [],this.onRegister,this.onBookmark,this.liveRecommendations=false,this.recommendationSection});
  final bool liveRecommendations;
  final Widget? recommendationSection;
  final EdmDemoStore store; final String studentName; final List<String> recommendedIds;
  final EdmEventAction? onRegister, onBookmark;
  @override State<EdmDiscoverPage> createState()=>_EdmDiscoverPageState();
}
class _EdmDiscoverPageState extends State<EdmDiscoverPage> {
  String query='',core='All',level='All',activity='All',mode='All',registration='All';
  DateTime? day;
  final searchController = TextEditingController();
  @override void dispose(){searchController.dispose();super.dispose();}
  bool get hasFilters => level!='All'||activity!='All'||mode!='All'||registration!='All'||day!=null;
  void resetSearch(){searchController.clear();setState((){query='';core='All';level='All';activity='All';mode='All';registration='All';day=null;});}
  bool matches(EdmEvent e) => e.status==published && e.end.isAfter(DateTime.now()) &&
    (core=='All'||e.core==core) && (level=='All'||e.level==level) && (activity=='All'||e.activity==activity) &&
    (mode=='All'||e.mode==mode) && (registration=='All'||e.registrationStatus==registration) &&
    (day==null||DateUtils.isSameDay(day,e.start)) && '${e.name} ${e.organiser} ${e.venue}'.toLowerCase().contains(query.toLowerCase().trim());
  void details(EdmEvent e)=>go(context,EdmDetailsPage(store:widget.store,event:e,onRegister:widget.onRegister,onBookmark:widget.onBookmark));
  Future<void> filters() async {
    var l=level,a=activity,m=mode,r=registration; DateTime? d=day;
    await showModalBottomSheet<void>(context:context,isScrollControlled:true,builder:(ctx)=>StatefulBuilder(builder:(ctx,local)=>SafeArea(child:SingleChildScrollView(padding:const EdgeInsets.all(22),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      heading('Filter events'),const SizedBox(height:16),
      dropdown('Event level',l,['All',...edmLevels],(v)=>local(()=>l=v)),const SizedBox(height:12),
      dropdown('Activity type',a,['All',...edmActivities],(v)=>local(()=>a=v)),const SizedBox(height:12),
      dropdown('Mode',m,['All',...edmModes],(v)=>local(()=>m=v)),const SizedBox(height:12),
      dropdown('Registration status',r,['All','Registration open','Full','Closed','Not yet open','Not required'],(v)=>local(()=>r=v)),
      const SizedBox(height:12),OutlinedButton.icon(onPressed:()async{final picked=await showDatePicker(context:ctx,initialDate:d??DateTime.now(),firstDate:DateTime(2020),lastDate:DateTime(2100)); if(picked!=null)local(()=>d=picked);},icon:const Icon(Icons.calendar_today),label:Text(d==null?'Any date':dateLabel(d!))),
      TextButton(onPressed:()=>local((){l='All';a='All';m='All';r='All';d=null;}),child:const Text('Reset filters')),
      FilledButton(onPressed:(){setState((){level=l;activity=a;mode=m;registration=r;day=d;});Navigator.pop(ctx);},child:const Text('Apply filters'))
    ])))));
  }
  int tab = 0;
  DateTime? calendarDay;


  Widget _studentEventCard(EdmEvent e) {
    final saved=widget.store.bookmarks.contains(e.id);
    final available=e.registrationStatus;
    return Padding(padding:const EdgeInsets.only(bottom:12),
      child:Material(color:EdmColors.white,clipBehavior:Clip.antiAlias,
        shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18),
          side:const BorderSide(color:EdmColors.border)),
        child:InkWell(borderRadius:BorderRadius.circular(18),onTap:()=>details(e),
          child:Padding(padding:const EdgeInsets.all(14),child:Row(
            crossAxisAlignment:CrossAxisAlignment.start,children:[
              _eventThumbnail(e),const SizedBox(width:12),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Wrap(spacing:6,runSpacing:5,children:[
                  EdmPill(e.core,coreColor(e.core)),
                  EdmPill(available,_statusColor(available)),
                ]),
                const SizedBox(height:8),
                Text(e.name,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:16)),
                const SizedBox(height:6),
                _edmMeta(Icons.calendar_today_outlined,
                  '${dateLabel(e.start)} · ${timeLabel(context,e.start)}'),
                const SizedBox(height:4),
                _edmMeta(Icons.location_on_outlined,e.venue),
                const SizedBox(height:6),
                Text(e.fee==0?'Free':'RM ${e.fee.toStringAsFixed(2)}',
                  style:const TextStyle(color:EdmColors.green,fontWeight:FontWeight.w700)),
              ])),
              IconButton(tooltip:saved?'Remove bookmark':'Save event',
                onPressed:()=>widget.onBookmark!=null?widget.onBookmark!(context,e):widget.store.toggleBookmark(e.id),
                icon:Icon(saved?Icons.bookmark:Icons.bookmark_border,color:EdmColors.green)),
            ])))));
  }

  Widget eventList({required bool saved}) {
    final now=DateTime.now();
    final events=widget.store.events.where((event) {
      if(event.status!=published||!event.end.isAfter(now)) return false;
      if(saved) return widget.store.bookmarks.contains(event.id);
      return calendarDay==null||DateUtils.isSameDay(calendarDay,event.start);
    }).toList()..sort((a,b)=>a.start.compareTo(b.start));
    return SafeArea(child:_edmPage([
      _sectionHeader(saved?Icons.bookmark_border:Icons.calendar_month_outlined,
        saved?'Saved events':'Event calendar',
        description:saved?'Keep track of events you are interested in.':'Explore upcoming event dates.'),
      const SizedBox(height:18),
      if(!saved)...[
        Wrap(spacing:8,runSpacing:6,children:[
          OutlinedButton.icon(icon:const Icon(Icons.calendar_today_outlined),
            label:Text(calendarDay==null?'Choose date':dateLabel(calendarDay!)),
            onPressed:()async{
              final selected=await showDatePicker(context:context,
                initialDate:calendarDay??now,firstDate:DateTime(2000),lastDate:DateTime(2100,12,31));
              if(mounted&&selected!=null) setState(()=>calendarDay=selected);
            }),
          if(calendarDay!=null) TextButton(onPressed:()=>setState(()=>calendarDay=null),child:const Text('Show all')),
        ]),const SizedBox(height:14),
      ],
      if(events.isEmpty)
        _emptyState(saved?Icons.bookmark_border:Icons.event_busy,
          saved?'No saved events':'No events for this date',
          saved?'Save an event from Home to find it here.':'Choose another date or view all upcoming events.',
          action: saved?OutlinedButton(onPressed:()=>setState(()=>tab=0),child:const Text('Explore events')):null),
      for(final e in events) _studentEventCard(e),
    ],key:PageStorageKey(saved?'saved':'calendar')));
  }

  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:widget.store,builder:(context,_) {
    final items=widget.store.events.where(matches).toList()..sort((a,b)=>a.start.compareTo(b.start));
    final recommended=items.where((e)=>widget.recommendedIds.contains(e.id)).toList();
    final discover = SafeArea(child:_edmPage([
      Container(
        padding:const EdgeInsets.all(20),
        decoration:BoxDecoration(color:EdmColors.green,borderRadius:BorderRadius.circular(24)),
        child:Row(children:[
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            const Text('Welcome back',style:TextStyle(color:EdmColors.tint)),
            const SizedBox(height:5),
            Text('Hi, ${widget.studentName}',style:const TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.w800)),
            const SizedBox(height:5),
            const Text('Find your next campus event.',style:TextStyle(color:EdmColors.white,fontSize:14)),
          ])),
          const SizedBox(width:12),
          Container(width:50,height:50,decoration:BoxDecoration(
            color:EdmColors.yellow,borderRadius:BorderRadius.circular(16)),
            child:const Icon(Icons.event_available_outlined,color:EdmColors.ink,size:27)),
        ]),
      ),
      const SizedBox(height:20),
      Row(children:[
        Expanded(child:TextField(controller:searchController,onChanged:(v)=>setState(()=>query=v),
          decoration:InputDecoration(hintText:'Search events, clubs, venues',prefixIcon:const Icon(Icons.search),
            suffixIcon:query.isEmpty?null:IconButton(tooltip:'Clear search',
              onPressed:(){searchController.clear();setState(()=>query='');},icon:const Icon(Icons.close))))),
        const SizedBox(width:10),
        Tooltip(message:'Filter events',child:FilledButton(onPressed:filters,
          style:FilledButton.styleFrom(minimumSize:const Size(54,54),padding:const EdgeInsets.all(15),
            backgroundColor:hasFilters?EdmColors.ink:EdmColors.green),child:const Icon(Icons.tune))),
      ]),
      const SizedBox(height:14),
      Wrap(spacing:8,runSpacing:5,children:[
        for(final coreName in ['All',...edmCores])
          ChoiceChip(label:Text(coreName),selected:core==coreName,
            selectedColor:EdmColors.green,backgroundColor:EdmColors.white,
            side:BorderSide(color:core==coreName?EdmColors.green:EdmColors.border),
            labelStyle:TextStyle(color:core==coreName?Colors.white:EdmColors.ink,fontWeight:FontWeight.w600),
            showCheckmark:false,onSelected:(_)=>setState(()=>core=coreName)),
      ]),
      if(hasFilters || core!='All' || query.trim().isNotEmpty)
        Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:resetSearch,
          icon:const Icon(Icons.close,size:17),label:const Text('Clear search and filters'))),
      const SizedBox(height:18),
      if(widget.liveRecommendations)...[
        widget.recommendationSection ?? const RecommendationSection(),
        const SizedBox(height:24),
      ]
      else if(recommended.isNotEmpty)...[
        heading('Recommended for you'),const SizedBox(height:12),
        _studentEventCard(recommended.first),const SizedBox(height:12),
      ],
      Row(children:[Expanded(child:heading('Upcoming events')),
        EdmPill('${items.length} ${items.length==1?'event':'events'}',EdmColors.tint)]),
      const SizedBox(height:12),
      if(items.isEmpty) _emptyState(Icons.search_off,'No matching events',
        'Try another search or change your filters.',
        action:OutlinedButton(onPressed:resetSearch,child:const Text('Reset filters'))),
      for(final e in items) _studentEventCard(e),
    ],key:const PageStorageKey('discover')));

    final saved = widget.store.events.where((e) =>
        e.status == published && e.end.isAfter(DateTime.now()) &&
        widget.store.bookmarks.contains(e.id)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));

    // Planning only. Connect the team's merit tracker when available.
    final planner = SafeArea(
      child: _edmPage([
          _sectionHeader(Icons.workspace_premium_outlined,'MyCSD planner',
            description:'Review your saved events by core. These are saved-event counts, not earned points.'),
          const SizedBox(height: 16),
          for (final name in edmCores)
            ExpansionTile(
              leading: Icon(coreIcon(name), color: EdmColors.green),
              title: Text(name),
              subtitle: Text('Saved events: ${saved.where((e) => e.core == name).length}'),
              children: [
                if (!saved.any((e) => e.core == name))
                  const ListTile(title: Text('No events saved for this core.')),
                for (final e in saved.where((e) => e.core == name))
                  ListTile(
                    title: Text(e.name),
                    subtitle: Text(dateLabel(e.start)),
                    onTap: () => details(e),
                  ),
              ],
            ),
        ],
        key:const PageStorageKey('planner'),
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
          labelBehavior: MediaQuery.sizeOf(context).width < 360
              ? NavigationDestinationLabelBehavior.onlyShowSelected
              : NavigationDestinationLabelBehavior.alwaysShow,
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
              selectedIcon: Icon(Icons.calendar_today, color: EdmColors.green),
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
  });
}
Widget dropdown(String label,String value,List<String> items,ValueChanged<String> change)=>
  DropdownButtonFormField<String>(
    key:ValueKey('$label:$value'),
    value:value,isExpanded:true,decoration:InputDecoration(labelText:label),
    items:[for(final item in {...items,value})
      DropdownMenuItem(value:item,child:Text(item,overflow:TextOverflow.ellipsis))],
    onChanged:(s){if(s!=null)change(s);},
  );

class EdmDetailsPage extends StatelessWidget {
  const EdmDetailsPage({super.key,required this.store,required this.event,this.onRegister,this.onBookmark});
  final EdmDemoStore store; final EdmEvent event; final EdmEventAction? onRegister,onBookmark;
  Widget tile(IconData icon,String label,String value,Color color)=>panel(
    Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Icon(icon,color:EdmColors.green,size:22),const SizedBox(height:8),
      Text(label,style:const TextStyle(color:EdmColors.muted,fontSize:13)),
      const SizedBox(height:4),Text(value,style:const TextStyle(fontWeight:FontWeight.w700)),
    ]),color:color,border:false);
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:store,builder:(context,_) {
    final e=store.events.firstWhere((x)=>x.id==event.id,orElse:()=>event);
    final rs=e.registrationStatus;
    final canRegister=rs=='Registration open'||rs=='Full';
    final day=DateUtils.isSameDay(e.start,e.end)?dateLabel(e.start):
      '${dateLabel(e.start)} – ${dateLabel(e.end)}';
    return Scaffold(
      appBar:AppBar(title:const Text('Event details')),
      body:_edmPage([
        ClipRRect(borderRadius:BorderRadius.circular(22),child:poster(e,height:230)),
        const SizedBox(height:18),
        Wrap(spacing:8,runSpacing:6,children:[
          EdmPill(e.core,coreColor(e.core)),EdmPill(e.status==published?rs:e.status,_statusColor(e.status==published?rs:e.status)),
          EdmPill(e.fee==0?'Free':'RM ${e.fee.toStringAsFixed(2)}',EdmColors.tint),
        ]),
        const SizedBox(height:14),
        Text(e.name,style:const TextStyle(fontSize:26,fontWeight:FontWeight.w800)),
        const SizedBox(height:6),_edmMeta(Icons.business_outlined,'Organised by ${e.organiser}'),
        const SizedBox(height:20),
        Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Expanded(child:tile(Icons.calendar_today_outlined,'Date',day,EdmColors.tint)),
          const SizedBox(width:10),
          Expanded(child:tile(Icons.access_time,'Time','${timeLabel(context,e.start)} – ${timeLabel(context,e.end)}',EdmColors.blue)),
        ]),
        const SizedBox(height:10),
        Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Expanded(child:tile(Icons.location_on_outlined,'Venue / mode','${e.venue} · ${e.mode}',EdmColors.tint)),
          const SizedBox(width:10),
          Expanded(child:tile(Icons.people_outline,'Registration',
            !e.registrationRequired?'No registration required':e.quota==null?'No participant limit':'${e.confirmedCount} / ${e.quota} places confirmed',
            EdmColors.yellow)),
        ]),
        const SizedBox(height:18),
        _sectionHeader(Icons.info_outline,'About this event'),
        const SizedBox(height:10),
        Text(e.description,style:const TextStyle(height:1.5)),
        const SizedBox(height:14),
        Wrap(spacing:8,runSpacing:8,children:[EdmPill(e.activity,EdmColors.tint),EdmPill(e.level,EdmColors.tint)]),
        const SizedBox(height:18),
        panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          _sectionHeader(Icons.assignment_outlined,'Registration information'),
          const SizedBox(height:12),
          _edmMeta(Icons.payments_outlined,e.fee==0?'Free event':'Fee: RM ${e.fee.toStringAsFixed(2)}'),
          if(e.registrationRequired&&e.registrationStart!=null)...[
            const SizedBox(height:8),_edmMeta(Icons.event_available_outlined,
              'Opens ${dateLabel(e.registrationStart!)} · ${timeLabel(context,e.registrationStart!)}')],
          if(e.registrationRequired&&e.deadline!=null)...[
            const SizedBox(height:8),_edmMeta(Icons.schedule,
              'Register by ${dateLabel(e.deadline!)} · ${timeLabel(context,e.deadline!)}')],
          if(e.registrationRequired&&e.deadline==null)...[const SizedBox(height:8),const Text('Registration deadline not specified.')],
        ])),
      ],width:820),
      bottomNavigationBar:SafeArea(child:Align(heightFactor:1,alignment:Alignment.center,
        child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:820),
          child:Padding(padding:const EdgeInsets.all(16),child:Row(children:[
            OutlinedButton(onPressed:()=>onBookmark!=null?onBookmark!(context,e):store.toggleBookmark(e.id),
              child:Icon(store.bookmarks.contains(e.id)?Icons.bookmark:Icons.bookmark_border,semanticLabel:'Bookmark')),
            const SizedBox(width:10),Expanded(child:FilledButton(
              onPressed:canRegister?(){if(onRegister!=null){onRegister!(context,e);}
                else{tell(context,'Registration is currently unavailable.');}}:null,
              child:Text(rs=='Full'?'View waiting list':rs=='Registration open'?'Register now':rs))),
          ]))))),
    );
  });
}

class EdmOrganizerPage extends StatefulWidget {
  const EdmOrganizerPage({super.key,required this.store,this.orgaId='demo-organiser',this.organiser='Student Council',this.liveProfile=false,this.organiserProfileBuilder});
  final bool liveProfile;
  final WidgetBuilder? organiserProfileBuilder;
  final EdmDemoStore store; final String orgaId,organiser;
  @override
  State<EdmOrganizerPage> createState() => _OrganizerState();
}

class _OrganizerState extends State<EdmOrganizerPage> {
  int tab = 0;
  String filter = 'All';
  void create() => go(context, EdmEventForm(store: widget.store,
      orgaId: widget.orgaId, organiser: widget.organiser));

  Widget summary(String label, String status, Color color, List<EdmEvent> events) {
    final n = events.where((e) => status == 'All' || e.status == status).length;
    return Expanded(child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => setState(() { tab = 1; filter = status; }),
      child: panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[
          Icon(status=='All'?Icons.event_note_outlined:status==pending?Icons.schedule:
            status==published?Icons.check_circle_outline:Icons.cancel_outlined,
            size:22,color:EdmColors.ink),
          const Spacer(),const Icon(Icons.chevron_right,size:18,color:EdmColors.muted),
        ]),
        const SizedBox(height:10),
        Text('$n',style:const TextStyle(fontSize:28,fontWeight:FontWeight.w800,color:EdmColors.ink)),
        Text(label,style:const TextStyle(color:EdmColors.ink,fontWeight:FontWeight.w600)),
      ]),color:color,border:false),
    ));
  }

  Future<void> logout() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Logout')),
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
      child: panel(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(e.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        _edmMeta(Icons.calendar_today_outlined,dateLabel(e.start)),
        const SizedBox(height:6),
        Align(alignment:Alignment.centerLeft,child:EdmPill(e.status,_statusColor(e.status))),
        const SizedBox(height: 12),
        if (!e.registrationRequired)
          const Text('Registration is not required.')
        else ...[
          Text(quota == null ? '$count confirmed · No quota' : '$count of $quota places confirmed',
            style: const TextStyle(fontWeight: FontWeight.w700, color: EdmColors.green)),
          if (quota != null && quota > 0) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(value: (count / quota).clamp(0.0, 1.0).toDouble()),
          ],
          const SizedBox(height: 6),
          Text('Registration: ${e.registrationStatus}'),
        ],
        const SizedBox(height: 10),
        OutlinedButton(onPressed: () => go(context,
            EdmOrganizerDetails(store: widget.store, event: e)),
          child: const Text('View event')),
      ])),
    );
  }

  Widget eventCard(EdmEvent e) => Padding(
    padding:const EdgeInsets.only(bottom:12),
    child:Material(color:EdmColors.white,clipBehavior:Clip.antiAlias,
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18),
        side:const BorderSide(color:EdmColors.border)),
      child:InkWell(borderRadius:BorderRadius.circular(18),
        onTap:()=>go(context,EdmOrganizerDetails(store:widget.store,event:e)),
        child:Padding(padding:const EdgeInsets.all(14),child:Row(
          crossAxisAlignment:CrossAxisAlignment.start,children:[
            _eventThumbnail(e),const SizedBox(width:12),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Wrap(spacing:6,runSpacing:5,children:[
                EdmPill(e.core,coreColor(e.core)),EdmPill(e.status,_statusColor(e.status)),
              ]),
              const SizedBox(height:8),
              Text(e.name,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w800)),
              const SizedBox(height:6),
              _edmMeta(Icons.calendar_today_outlined,'${dateLabel(e.start)} · ${timeLabel(context,e.start)}'),
              const SizedBox(height:4),_edmMeta(Icons.location_on_outlined,e.venue),
              const SizedBox(height:6),
              Text('${e.committee.length} committee member${e.committee.length==1?'':'s'}',
                style:const TextStyle(color:EdmColors.green,fontWeight:FontWeight.w600)),
            ])),
            const Icon(Icons.chevron_right,color:EdmColors.muted),
          ])))));

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.store,
    builder: (context, _) {
      final events = widget.store.events.where((e) => e.orgaId == widget.orgaId)
          .toList().reversed.toList();
      final visible = tab == 0 ? events.take(3) : events.where((e) =>
          filter == 'All' || e.status == filter);
      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(
            ['Organiser dashboard', 'My Events', 'Participants', 'Profile'][tab],
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            IconButton(
              tooltip: 'Logout',
              onPressed: logout,
              icon: const Icon(Icons.logout_rounded, color: EdmColors.green),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Align(alignment: Alignment.topCenter,
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 920),
            child: ListView(key: PageStorageKey('organiser-$tab-$filter'),
              padding: const EdgeInsets.all(18), children: [
                if (tab == 0) ...[
                  panel(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(children:[
                      const Expanded(child:Text('Welcome back',style:TextStyle(color:EdmColors.tint))),
                      Container(width:44,height:44,decoration:BoxDecoration(
                        color:EdmColors.yellow,borderRadius:BorderRadius.circular(14)),
                        child:const Icon(Icons.business_outlined,color:EdmColors.ink)),
                    ]),
                    const SizedBox(height: 4),
                    Text(widget.organiser, style: const TextStyle(color: Colors.white,
                      fontWeight: FontWeight.bold, fontSize: 22)),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: EdmColors.yellow,
                          foregroundColor: EdmColors.ink),
                      onPressed: create, icon: const Icon(Icons.add), label: const Text('Create event')),
                  ]), color: EdmColors.green, border: false),
                  const SizedBox(height: 22),
                  heading('Event overview'),
                  const SizedBox(height: 12),
                  Row(children: [summary('Total events','All',EdmColors.tint,events),
                    const SizedBox(width: 10), summary('Pending verification',pending,EdmColors.yellow,events)]),
                  const SizedBox(height: 10),
                  Row(children: [summary('Published',published,EdmColors.blue,events),
                    const SizedBox(width: 10), summary('Rejected',rejected,EdmColors.pink,events)]),
                  const SizedBox(height:22),
                  Row(children:[Expanded(child:heading('Recent events')),
                    TextButton(onPressed:()=>setState((){tab=1;filter='All';}),child:const Text('View all'))]),
                ] else if (tab == 1) ...[
                  FilledButton.icon(onPressed: create, icon: const Icon(Icons.add),
                    label: const Text('Create event')),
                  const SizedBox(height: 12),
                  dropdown('Event status', filter, ['All',pending,published,rejected,cancelled],
                    (v) => setState(() => filter = v)),
                ] else if (tab == 2) ...[
                  heading('Registration overview'),
                  const SizedBox(height: 8),
                  const Text('Registration summary. Full participant and attendance records are currently unavailable.'),
                  const SizedBox(height: 16),
                  if (events.isEmpty) _emptyState(Icons.groups_outlined,'No registrations to display',
                    'Create an event to view its registration summary.',
                    action:OutlinedButton(onPressed:create,child:const Text('Create event'))),
                  for (final e in events) participantCard(e),
                ] else ...[
                  panel(Column(children: [
                    const CircleAvatar(radius: 32, backgroundColor: EdmColors.green,
                        child: Icon(Icons.business, color: Colors.white, size: 30)),
                    const SizedBox(height: 12),
                    heading(widget.organiser),
                    const Text('Organiser account'),
                    const SizedBox(height: 14),
                    Text('Events this session: ${events.length}'),
                  ]), color: EdmColors.tint, border: false),
                  const SizedBox(height: 16),
                  FilledButton.icon(onPressed: logout, icon: const Icon(Icons.logout),
                      label: const Text('Logout')),
                ],
                const SizedBox(height: 12),
                if (tab < 2) ...[
                  if (visible.isEmpty) _emptyState(Icons.event_note_outlined,
                      events.isEmpty?'No events yet':'No matching events',
                      events.isEmpty?'Create your first event to get started.':'Try a different event status.',
                      action:OutlinedButton(onPressed:events.isEmpty?create:()=>setState(()=>filter='All'),
                        child:Text(events.isEmpty?'Create event':'Show all events'))),
                  for (final e in visible) eventCard(e),
                ],
                if(events.isNotEmpty && tab==1)
                  const Padding(padding:EdgeInsets.only(top:6),child:Text(
                    'Event and committee changes are kept for this session only.',
                    style:TextStyle(color:EdmColors.muted,fontSize:12))),
              ]))),
        bottomNavigationBar: NavigationBar(
          labelBehavior: MediaQuery.sizeOf(context).width < 400
              ? NavigationDestinationLabelBehavior.onlyShowSelected
              : NavigationDestinationLabelBehavior.alwaysShow,
          selectedIndex: tab, indicatorColor: EdmColors.tint, backgroundColor: Colors.white,
          elevation: 0, height: 72,
          onDestinationSelected: (v) {
            if (v == 3 && widget.liveProfile) {
              final builder = widget.organiserProfileBuilder;
              if (builder != null) {
                Navigator.of(context).push(MaterialPageRoute<void>(builder:builder));
              } else {
                go(context, const OrganiserProfilePage());
              }
              return;
            }
            setState(() { tab = v; filter = 'All'; });
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined),
              selectedIcon:Icon(Icons.home,color:EdmColors.green),label:'Home'),
            NavigationDestination(icon: Icon(Icons.event_outlined),
              selectedIcon:Icon(Icons.event,color:EdmColors.green),label:'My Events'),
            NavigationDestination(icon: Icon(Icons.groups_outlined),
              selectedIcon:Icon(Icons.groups,color:EdmColors.green),label:'Participants'),
            NavigationDestination(icon: Icon(Icons.person_outline),
              selectedIcon:Icon(Icons.person,color:EdmColors.green),label:'Profile'),
          ],
        ),
      );
    },
  );
}

class EdmOrganizerDetails extends StatelessWidget {
  const EdmOrganizerDetails({super.key,required this.store,required this.event});
  final EdmDemoStore store; final EdmEvent event;
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:store,builder:(context,_) {
    final e=store.events.firstWhere((x)=>x.id==event.id,orElse:()=>event);
    final editable=e.status==pending||e.status==rejected||e.status==published;
    return Scaffold(appBar:AppBar(title:const Text('Manage event')),body:_edmPage([
      ClipRRect(borderRadius:BorderRadius.circular(20),child:poster(e)),const SizedBox(height:16),Wrap(spacing:8,children:[EdmPill(e.core,coreColor(e.core)),EdmPill(e.status,e.status==rejected?EdmColors.pink:EdmColors.tint)]),const SizedBox(height:12),heading(e.name),Text('${dateLabel(e.start)} · ${e.venue}'),const SizedBox(height:16),panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('Verification'),const SizedBox(height:8),Text('Approval code: ${e.approvalCode}'),Text('Status: ${e.status}'),if(e.rejectionReason!=null)Text('Reason: ${e.rejectionReason}')]),color:EdmColors.tint,border:false),const SizedBox(height:16),Text(e.description),const SizedBox(height:12),Text(e.registrationRequired?'Registration required · ${e.quota==null?'Unlimited quota':'${e.quota} seats'}':'No registration required'),const SizedBox(height:20),
      _sectionHeader(Icons.groups_outlined,'Event committee (${e.committee.length})'),
      if(e.committee.isEmpty) const Padding(padding:EdgeInsets.only(top:8),child:Text('No committee members assigned.')),
      _roster(e.committee),
      const SizedBox(height: 16),
      if(editable)FilledButton.icon(onPressed:()=>go(context,EdmEventForm(store:store,orgaId:e.orgaId,organiser:e.organiser,existing:e)),icon:const Icon(Icons.edit_outlined),label:Text(e.status==rejected?'Edit and resubmit':'Edit event')),
      if(editable)...[const SizedBox(height:8),OutlinedButton(onPressed:()async{final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Cancel this event?'),content:const Text('Students will no longer be able to register.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Keep event')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Cancel event'))]));if(yes==true)store.cancel(e);},child:const Text('Cancel event'))]
    ],width:820));
  });
}

class EdmEventForm extends StatefulWidget {
  const EdmEventForm({super.key,required this.store,required this.orgaId,required this.organiser,this.existing});
  final EdmDemoStore store; final String orgaId,organiser; final EdmEvent? existing;
  @override State<EdmEventForm> createState()=>_EdmEventFormState();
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
      builder: (dialog) => StatefulBuilder(builder: (ctx, refresh) {
        return AlertDialog(
          scrollable: true,
          title: Text(old == null ? 'Add committee member' : 'Edit member'),
          content: Form(key: form, child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 16),
              TextFormField(
                initialValue: number,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Matric number'),
                onChanged: (v) => refresh(() => number = v),
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Enter a matric number.';
                  for (var i = 0; i < members.length; i++) {
                    if (i != index && members[i].matric == v) return 'Already assigned.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: position, isExpanded: true,
                decoration: const InputDecoration(labelText: 'Committee position'),
                items: [for (final role in _positions)
                  DropdownMenuItem(value: role, child: Text(role, overflow: TextOverflow.ellipsis))],
                onChanged: (v) => refresh(() => position = v),
                validator: (v) => v == null ? 'Select a position.' : null,
              ),
            ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Cancel')),
            FilledButton(onPressed: () {
              if (!form.currentState!.validate()) return;
              Navigator.pop(dialog, EdmMember(number, position!));
            }, child: Text(old == null ? 'Add member' : 'Save changes')),
          ],
        );
      }),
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

  final key=GlobalKey<FormState>();
  late final TextEditingController name,description,venue,fee,quota,code;
  late String core,activity,level,mode; late bool requiredReg,limited;
  DateTime? start,end,regStart,deadline; Uint8List? image; String? imageUrl;
  @override void initState(){super.initState();final e=widget.existing;
    if (e != null) members.addAll(e.committee);
    name=TextEditingController(text:e?.name);description=TextEditingController(text:e?.description);venue=TextEditingController(text:e?.venue);fee=TextEditingController(text:e?.fee.toStringAsFixed(2)??'0');quota=TextEditingController(text:e?.quota?.toString()??'');code=TextEditingController(text:e?.approvalCode);core=e?.core??edmCores.first;activity=e?.activity??edmActivities.first;level=e?.level??'University';mode=e?.mode??'Physical';requiredReg=e?.registrationRequired??true;limited=e==null||e.quota!=null;start=e?.start;end=e?.end;regStart=e?.registrationStart;deadline=e?.deadline;image=e?.poster;imageUrl=e?.posterUrl;
  }
  @override void dispose(){for(final c in [name,description,venue,fee,quota,code]){c.dispose();}super.dispose();}
  Widget field(String label,TextEditingController controller,{String? hint,int lines=1,TextInputType? type,String? Function(String?)? validator})=>Padding(padding:const EdgeInsets.only(bottom:16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(fontWeight:FontWeight.w700)),const SizedBox(height:7),TextFormField(controller:controller,maxLines:lines,keyboardType:type,decoration:InputDecoration(hintText:hint),validator:validator??(v)=>v==null||v.trim().isEmpty?'Required':null)]));
  Future<void> pickPoster() async {try{final file=await ImagePicker().pickImage(source:ImageSource.gallery,maxWidth:1400,imageQuality:85);if(file==null)return;final bytes=await file.readAsBytes();if(!mounted)return;setState((){image=bytes;imageUrl=null;});}catch(_){if(mounted)tell(context,'Unable to select image. Please try again.');}}
  Future<void> pickDateTime(DateTime? value,ValueChanged<DateTime> set) async {final d=await showDatePicker(context:context,initialDate:value??DateTime.now(),firstDate:DateTime(2020),lastDate:DateTime(2100));if(d==null||!mounted)return;final t=await showTimePicker(context:context,initialTime:value==null?const TimeOfDay(hour:9,minute:0):TimeOfDay.fromDateTime(value));if(t==null||!mounted)return;setState(()=>set(DateTime(d.year,d.month,d.day,t.hour,t.minute)));}
  Widget dateField(String label,DateTime? value,ValueChanged<DateTime> set)=>Padding(padding:const EdgeInsets.only(bottom:12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(fontWeight:FontWeight.w700)),const SizedBox(height:5),SizedBox(width:double.infinity,child:OutlinedButton.icon(onPressed:()=>pickDateTime(value,set),icon:const Icon(Icons.calendar_today,size:18),label:Text(value==null?'Select date and time':'${dateLabel(value)} · ${timeLabel(context,value)}')))]));
  void submit(){
    if (members.isEmpty) {
      tell(context, 'Add at least one event committee member before submitting.');
      return;
    }
    if(!key.currentState!.validate())return;
    if(start==null||end==null||!end!.isAfter(start!)){tell(context,'Select a valid event start and end date.');return;}
    if(!start!.isAfter(DateTime.now())){tell(context,'The event must start in the future.');return;}
    if(requiredReg&&(deadline==null||deadline!.isAfter(start!)||!deadline!.isAfter(DateTime.now())||(regStart!=null&&!deadline!.isAfter(regStart!)))){tell(context,'Choose a future registration deadline before the event and after registration opens.');return;}
    if(requiredReg&&limited&&widget.existing!=null&&int.parse(quota.text.trim())<widget.existing!.confirmedCount){tell(context,'Quota cannot be below confirmed registrations.');return;}
    if(widget.store.duplicateCode(code.text.trim(),widget.existing?.id)){tell(context,'This approval code is already used by another event.');return;}
    final e=EdmEvent(committee: List<EdmMember>.unmodifiable(members), id:widget.existing?.id??'local-${DateTime.now().microsecondsSinceEpoch}',orgaId:widget.orgaId,organiser:widget.organiser,name:name.text.trim(),description:description.text.trim(),core:core,activity:activity,level:level,mode:mode,venue:venue.text.trim(),start:start!,end:end!,approvalCode:code.text.trim(),status:pending,fee:double.parse(fee.text.trim()),registrationRequired:requiredReg,quota:requiredReg&&limited?int.parse(quota.text.trim()):null,registrationStart:requiredReg?regStart:null,deadline:requiredReg?deadline:null,poster:image,posterUrl:imageUrl,confirmedCount:widget.existing?.confirmedCount??0);
    widget.store.save(e);
    tell(context,'Event submitted for verification.');
    Navigator.pop(context);}
  Widget _formSection(IconData icon,String title,List<Widget> children,
      {String? description})=>panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    _sectionHeader(icon,title,description:description),const SizedBox(height:18),...children,
  ]));

  Widget _posterField() => Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Text('Event poster',style:const TextStyle(fontWeight:FontWeight.w700)),
    const SizedBox(height:8),
    InkWell(onTap:pickPoster,borderRadius:BorderRadius.circular(18),
      child:panel(
        image!=null || (imageUrl!=null && imageUrl!.isNotEmpty)
          ? ClipRRect(borderRadius:BorderRadius.circular(12),child:
            image!=null?Image.memory(image!,height:170,width:double.infinity,fit:BoxFit.cover):
              Image.network(imageUrl!,height:170,width:double.infinity,fit:BoxFit.cover,
                errorBuilder:(_,__,___)=>const Text('Poster unavailable. Tap to replace.')))
          : const Column(children:[
            Icon(Icons.add_photo_alternate_outlined,size:32,color:EdmColors.green),
            SizedBox(height:6),Text('Upload event poster',style:TextStyle(fontWeight:FontWeight.w700)),
            Text('Optional',style:TextStyle(color:EdmColors.muted,fontSize:12)),
          ]),color:EdmColors.tint,border:false)),
    if(image!=null || (imageUrl!=null && imageUrl!.isNotEmpty))
      Wrap(spacing:8,children:[
        TextButton.icon(onPressed:pickPoster,icon:const Icon(Icons.edit_outlined),label:const Text('Change poster')),
        TextButton.icon(onPressed:()=>setState((){image=null;imageUrl=null;}),icon:const Icon(Icons.delete_outline),label:const Text('Remove')),
      ]),
  ]);

  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(widget.existing==null?'Create event':'Edit event',
      style:const TextStyle(fontWeight:FontWeight.w800))),
    body:SafeArea(child:Align(alignment:Alignment.topCenter,
      child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:840),
        child:Form(key:key,child:SingleChildScrollView(
          padding:const EdgeInsets.fromLTRB(20,16,20,24),
          child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            _formSection(Icons.event_note_outlined,'Event details',[
              field('Event title',name,hint:'Enter event title'),
              field('Description',description,lines:3,hint:'Describe the activity'),
              _posterField(),
            ]),
            const SizedBox(height:14),
            _formSection(Icons.category_outlined,'Category and event type',[
              const Text('MyCSD core (select one)',style:TextStyle(fontWeight:FontWeight.w700)),
              const SizedBox(height:8),
              Wrap(spacing:8,runSpacing:5,children:[
                for(final item in {...edmCores,core})
                  ChoiceChip(label:Text(item),selected:core==item,
                    selectedColor:EdmColors.green,backgroundColor:EdmColors.white,
                    labelStyle:TextStyle(color:core==item?Colors.white:EdmColors.ink),
                    showCheckmark:false,onSelected:(_)=>setState(()=>core=item)),
              ]),
              const SizedBox(height:16),
              dropdown('Activity type',activity,edmActivities,(v)=>setState(()=>activity=v)),
              const SizedBox(height:12),
              dropdown('Event level',level,edmLevels,(v)=>setState(()=>level=v)),
              const SizedBox(height:12),
              dropdown('Event mode',mode,edmModes,(v)=>setState(()=>mode=v)),
            ]),
            const SizedBox(height:14),
            _formSection(Icons.calendar_today_outlined,'Schedule and venue',[
              dateField('Event starts',start,(v)=>start=v),
              dateField('Event ends',end,(v)=>end=v),
              field('Venue / online meeting information',venue),
              field('Event fee (RM)',fee,type:const TextInputType.numberWithOptions(decimal:true),
                validator:(v){final n=double.tryParse(v??'');return n==null||!n.isFinite||n<0?'Enter a valid non-negative fee':null;}),
            ]),
            const SizedBox(height:14),
            _formSection(Icons.assignment_outlined,'Registration settings',[
              SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Registration required'),
                value:requiredReg,onChanged:(v)=>setState(()=>requiredReg=v)),
              if(requiredReg)...[
                SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Limited participant quota'),
                  subtitle:const Text('Turn off for unlimited registrations'),value:limited,onChanged:(v)=>setState(()=>limited=v)),
                if(limited)field('Participant quota',quota,type:TextInputType.number,
                  validator:(v){final n=int.tryParse(v??'');return n==null||n<=0?'Enter a positive number':null;}),
                dateField('Registration opens (optional)',regStart,(v)=>regStart=v),
                if(regStart!=null) Align(alignment:Alignment.centerLeft,child:TextButton(
                  onPressed:()=>setState(()=>regStart=null),child:const Text('Remove opening date'))),
                dateField('Register by',deadline,(v)=>deadline=v),
              ],
            ]),
            const SizedBox(height:14),
            _formSection(Icons.groups_outlined,'Event committee (${members.length})',[
              const Text('Assign at least one student using their matric number.'),
              const SizedBox(height:5),
              const Text('Matric numbers are not yet verified.',style:TextStyle(fontSize:12,color:EdmColors.muted)),
              _roster(members,edit:(i)=>editMember(i),remove:(i)=>setState(()=>members.removeAt(i))),
              const SizedBox(height:12),
              OutlinedButton.icon(onPressed:()=>editMember(),icon:const Icon(Icons.person_add_outlined),
                label:const Text('Add committee member')),
            ]),
            const SizedBox(height:14),
            _formSection(Icons.verified_user_outlined,'University approval',[
              field('Approval code',code,hint:'Enter university-issued code'),
              panel(const Text('Your event remains unpublished until an administrator verifies the code. Edited events are also submitted for review.'),
                color:EdmColors.tint,border:false),
            ]),
          ]),
        )),
      ),
    )),
    bottomNavigationBar:SafeArea(child:Align(heightFactor:1,alignment:Alignment.center,
      child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:840),
        child:Padding(padding:const EdgeInsets.all(16),child:SizedBox(width:double.infinity,
          child:FilledButton.icon(onPressed:submit,icon:const Icon(Icons.send_outlined),label:const Text('Submit for verification'))))))),
  );
}

class EdmAdminPage extends StatelessWidget {
  const EdmAdminPage({super.key,required this.store});final EdmDemoStore store;
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:store,builder:(context,_) {
    final items=store.events.where((e)=>e.status==pending).toList();
    return Scaffold(appBar:AppBar(title:const Text('Event verification')),body:_edmPage([heading('Pending submissions'),const SizedBox(height:5),Text('${items.length} awaiting review'),const SizedBox(height:16),if(items.isEmpty)_emptyState(Icons.verified_outlined,'All caught up','No submissions waiting for review.'),...items.map((e)=>Padding(padding:const EdgeInsets.only(bottom:12),child:InkWell(onTap:()=>go(context,EdmAdminReview(store:store,event:e)),child:panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const EdmPill(pending,EdmColors.yellow),const SizedBox(height:8),heading(e.name),Text(e.organiser),Text(dateLabel(e.start)),const Align(alignment:Alignment.centerRight,child:Icon(Icons.chevron_right))]))))) ]));
  });
}
class EdmAdminReview extends StatefulWidget {
  const EdmAdminReview({super.key,required this.store,required this.event});final EdmDemoStore store;final EdmEvent event;
  @override State<EdmAdminReview> createState()=>_EdmAdminReviewState();
}
class _EdmAdminReviewState extends State<EdmAdminReview> {
  bool checked=false; final reason=TextEditingController();
  @override void dispose(){reason.dispose();super.dispose();}
  Future<void> reject() async {reason.clear();final value=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Reject submission'),content:TextField(controller:reason,decoration:const InputDecoration(labelText:'Reason for rejection'),maxLines:3),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Back')),TextButton(onPressed:(){if(reason.text.trim().isEmpty){return;}Navigator.pop(ctx,reason.text.trim());},child:const Text('Reject'))]));if(value!=null&&mounted){widget.store.decide(widget.event,false,reason:value);Navigator.pop(context);}}
  @override Widget build(BuildContext context){final e=widget.event;return Scaffold(appBar:AppBar(title:const Text('Review submission')),body:_edmPage([ClipRRect(borderRadius:BorderRadius.circular(20),child:poster(e)),const SizedBox(height:16),const EdmPill(pending,EdmColors.yellow),const SizedBox(height:10),heading(e.name),Text('Organised by ${e.organiser}'),const SizedBox(height:14),Text(e.description),Text('${dateLabel(e.start)} · ${e.venue}'),Text('${e.core} · ${e.activity} · ${e.level} · ${e.mode}'),const SizedBox(height:16),panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('Approval code'),const SizedBox(height:8),SelectableText(e.approvalCode,style:const TextStyle(fontSize:20,fontWeight:FontWeight.w800)),TextButton.icon(onPressed:(){Clipboard.setData(ClipboardData(text:e.approvalCode));tell(context,'Code copied');},icon:const Icon(Icons.copy),label:const Text('Copy code')),const Text('Check the code and event details using the authorized university source. Verification must be completed using the official university source.'),CheckboxListTile(contentPadding:EdgeInsets.zero,title:const Text('I have verified the code and event details'),value:checked,onChanged:(v)=>setState(()=>checked=v??false))]),color:EdmColors.tint,border:false),const SizedBox(height:20),FilledButton(onPressed:checked?(){widget.store.decide(e,true);Navigator.pop(context);}:null,child:const Text('Approve and publish')),const SizedBox(height:10),OutlinedButton(onPressed:reject,child:const Text('Reject submission'))]));}
}

// Demo-only entry point. Replace role selection with the group's actual auth routing.
class EdmDemoHome extends StatefulWidget {
  const EdmDemoHome({super.key});
  @override State<EdmDemoHome> createState()=>_EdmDemoHomeState();
}
class _EdmDemoHomeState extends State<EdmDemoHome>{
  final store=EdmDemoStore();
  @override void dispose(){store.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('MyCSD · EDM preview')),body:ListView(padding:const EdgeInsets.all(20),children:[panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('Campus Bloom'),const SizedBox(height:8),const Text('Select a role to preview its screens using sample data.')]),color:EdmColors.yellow,border:false),const SizedBox(height:18),FilledButton.icon(onPressed:()=>go(context,EdmDiscoverPage(store:store,recommendedIds:const['E001'])),icon:const Icon(Icons.explore_outlined),label:const Text('Student · Discover')),const SizedBox(height:12),FilledButton.icon(onPressed:()=>go(context,EdmOrganizerPage(store:store)),icon:const Icon(Icons.event_outlined),label:const Text('Organiser · My events')),const SizedBox(height:12),FilledButton.icon(onPressed:()=>go(context,EdmAdminPage(store:store)),icon:const Icon(Icons.verified_user_outlined),label:const Text('Admin · Verify events')),const SizedBox(height:20),const Text('Changes are shared between preview screens until the app restarts. Registration, authentication and official verification are not connected.') ]));
}
