import 'package:flutter/material.dart';

void main() => runApp(const CutClubApp());

abstract final class Palette {
  static const bg = Color(0xFF0B0B10);
  static const panel = Color(0xFF14141C);
  static const raised = Color(0xFF1B1B26);
  static const line = Color(0xFF292936);
  static const ink = Color(0xFFF4F2FA);
  static const muted = Color(0xFF92909F);
  static const accent = Color(0xFF9B7BFF);
  static const accentSoft = Color(0xFF30264F);
  static const green = Color(0xFF73D6A5);
  static const blue = Color(0xFF80B8FF);
  static const orange = Color(0xFFFFB978);
}

class CutClubApp extends StatelessWidget {
  const CutClubApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Cut Club',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Palette.bg,
      colorScheme: const ColorScheme.dark(primary: Palette.accent, surface: Palette.panel),
      useMaterial3: true,
    ),
    home: const ProjectHubPage(),
  );
}

class ProjectHubPage extends StatefulWidget {
  const ProjectHubPage({super.key});

  @override
  State<ProjectHubPage> createState() => _ProjectHubPageState();
}

class _ProjectHubPageState extends State<ProjectHubPage> {
  int _section = 0;
  final List<VideoProject> _projects = [
    VideoProject('Building my own AI tool', 'YouTube video · Edited yesterday', '12:48', 'Yesterday', const Color(0xFF6550A5), Icons.code_rounded),
    VideoProject('Linux developer setup', 'YouTube video · Edited 3 days ago', '08:16', '3 days ago', const Color(0xFF315E68), Icons.terminal_rounded),
    VideoProject('Cut Club — first look', 'Product showcase · Edited last week', '04:32', 'Last week', const Color(0xFF79503C), Icons.movie_creation_outlined),
  ];

  void _newProject() {
    showDialog<void>(
      context: context,
      builder: (_) => NewProjectDialog(onCreate: (name, format) {
        setState(() => _projects.insert(0, VideoProject(
          name, format + ' · New project', '00:00', 'Just now', Palette.accentSoft, Icons.video_camera_back_outlined,
        )));
      }),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: LayoutBuilder(builder: (context, constraints) {
      final compact = constraints.maxWidth < 900;
      return Row(children: [
        if (!compact) _Sidebar(selected: _section, onSelect: (v) => setState(() => _section = v)),
        Expanded(child: Column(children: [
          _TopBar(compact: compact, onCreate: _newProject),
          Expanded(child: _section == 0 ? _dashboard(compact) : _sectionPage(_section)),
        ])),
      ]);
    }),
  );

  Widget _dashboard(bool compact) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(compact ? 20 : 36, 30, compact ? 20 : 36, 40),
    child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1320),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Your creative space.', style: TextStyle(fontSize: 30, height: 1.2, fontWeight: FontWeight.w700, letterSpacing: -0.8)),
        const SizedBox(height: 8),
        const Text('Pick up where you left off, or start something new.', style: TextStyle(color: Palette.muted, fontSize: 14)),
        const SizedBox(height: 28),
        _CreateBanner(onCreate: _newProject),
        const SizedBox(height: 38),
        _SectionHeading('Recent projects', trailing: TextButton(
          onPressed: () => setState(() => _section = 1),
          child: const Text('All projects →', style: TextStyle(color: Palette.muted)),
        )),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, box) {
          final columns = box.maxWidth > 1000 ? 3 : box.maxWidth > 620 ? 2 : 1;
          return Wrap(spacing: 16, runSpacing: 16, children: _projects.take(3).map((p) => SizedBox(
            width: (box.maxWidth - (columns - 1) * 16) / columns,
            child: _ProjectCard(project: p),
          )).toList());
        }),
        const SizedBox(height: 38),
        const _SectionHeading('Ideas for your next video'),
        const SizedBox(height: 7),
        const Text('A little inspiration for your next developer story.', style: TextStyle(color: Palette.muted, fontSize: 13)),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, box) {
          final columns = box.maxWidth > 1000 ? 3 : box.maxWidth > 620 ? 2 : 1;
          return Wrap(spacing: 16, runSpacing: 16, children: _ideas.map((idea) => SizedBox(
            width: (box.maxWidth - (columns - 1) * 16) / columns,
            child: _IdeaCard(idea: idea, onUse: _newProject),
          )).toList());
        }),
        const SizedBox(height: 30),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: Palette.panel, borderRadius: BorderRadius.circular(14), border: Border.all(color: Palette.line)),
          child: const Row(children: [
            Icon(Icons.auto_awesome, color: Palette.accent),
            SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Your AI editing partner', style: TextStyle(fontWeight: FontWeight.w600)),
              SizedBox(height: 3),
              Text('Describe the video you want. Cut Club will help shape the edit.', style: TextStyle(color: Palette.muted, fontSize: 12)),
            ])),
            Text('COMING SOON', style: TextStyle(color: Palette.accent, fontSize: 9, letterSpacing: 1, fontWeight: FontWeight.w700)),
          ]),
        ),
      ]),
    )),
  );

  Widget _sectionPage(int section) {
    final titles = ['Home', 'Projects', 'Video ideas', 'Settings'];
    final subtitles = ['Your creative space.', 'All of your edits, in one place.', 'Find a story in your footage.', 'Make Cut Club feel like yours.'];
    final icons = [Icons.home_rounded, Icons.video_library_outlined, Icons.lightbulb_outline, Icons.settings_outlined];
    return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icons[section], size: 42, color: Palette.accent),
      const SizedBox(height: 16),
      Text(titles[section], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      Text(subtitles[section], style: const TextStyle(color: Palette.muted)),
      const SizedBox(height: 18),
      OutlinedButton(onPressed: () => setState(() => _section = 0), child: const Text('Back to home')),
    ]));
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.selected, required this.onSelect});
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Container(
    width: 238,
    padding: const EdgeInsets.fromLTRB(18, 24, 14, 18),
    decoration: const BoxDecoration(color: Color(0xFF101017), border: Border(right: BorderSide(color: Palette.line))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 34, height: 34, decoration: BoxDecoration(color: Palette.accent, borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.content_cut_rounded, color: Colors.white, size: 19)),
        const SizedBox(width: 10),
        const Text('CUT CLUB', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5, fontSize: 15)),
      ]),
      const SizedBox(height: 42),
      const _NavLabel('WORKSPACE'),
      const SizedBox(height: 10),
      _NavItem(Icons.home_rounded, 'Home', selected == 0, () => onSelect(0)),
      _NavItem(Icons.video_library_outlined, 'Projects', selected == 1, () => onSelect(1)),
      _NavItem(Icons.lightbulb_outline_rounded, 'Video ideas', selected == 2, () => onSelect(2)),
      const SizedBox(height: 28),
      const _NavLabel('TOOLS'),
      const SizedBox(height: 10),
      _NavItem(Icons.auto_awesome, 'AI Assistant', false, () => _notice(context, 'AI Assistant')),
      _NavItem(Icons.folder_open_outlined, 'Media library', false, () => _notice(context, 'Media library')),
      const Spacer(),
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: Palette.panel, borderRadius: BorderRadius.circular(12), border: Border.all(color: Palette.line)),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.memory_rounded, color: Palette.green, size: 18),
          SizedBox(height: 9),
          Text('Local-first editing', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          SizedBox(height: 4),
          Text('Your footage stays on your machine.', style: TextStyle(fontSize: 11, color: Palette.muted, height: 1.4)),
        ]),
      ),
      const SizedBox(height: 14),
      _NavItem(Icons.settings_outlined, 'Settings', selected == 3, () => onSelect(3)),
      const SizedBox(height: 8),
      const Text('CUT CLUB  ·  EARLY ACCESS', style: TextStyle(color: Palette.muted, fontSize: 9, letterSpacing: 1)),
    ]),
  );

  static void _notice(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(feature + ' will arrive in a future build.')));
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.compact, required this.onCreate});
  final bool compact;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => Container(
    height: 72,
    padding: EdgeInsets.symmetric(horizontal: compact ? 20 : 32),
    decoration: const BoxDecoration(color: Palette.bg, border: Border(bottom: BorderSide(color: Palette.line))),
    child: Row(children: [
      if (compact) ...[
        const Icon(Icons.content_cut_rounded, color: Palette.accent),
        const SizedBox(width: 9),
        const Text('CUT CLUB', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2)),
      ] else
        const Text('WORKSPACE  /  OVERVIEW', style: TextStyle(color: Palette.muted, fontSize: 11, letterSpacing: 1.1)),
      const Spacer(),
      if (!compact) Container(
        width: 230, height: 36, padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(color: Palette.panel, borderRadius: BorderRadius.circular(9), border: Border.all(color: Palette.line)),
        child: const Row(children: [
          Icon(Icons.search_rounded, size: 17, color: Palette.muted),
          SizedBox(width: 8),
          Text('Search projects...', style: TextStyle(color: Palette.muted, fontSize: 12)),
          Spacer(),
          Text('Ctrl K', style: TextStyle(color: Palette.muted, fontSize: 10)),
        ]),
      ),
      const SizedBox(width: 12),
      IconButton(onPressed: () {}, tooltip: 'Notifications', icon: const Icon(Icons.notifications_none_rounded, color: Palette.muted, size: 20)),
      const SizedBox(width: 6),
      Container(width: 32, height: 32, decoration: const BoxDecoration(color: Palette.accentSoft, shape: BoxShape.circle),
        child: const Center(child: Text('C', style: TextStyle(fontWeight: FontWeight.w700)))),
      const SizedBox(width: 12),
      if (!compact) FilledButton.icon(
        onPressed: onCreate,
        icon: const Icon(Icons.add_rounded, size: 18),
        label: const Text('New project'),
        style: FilledButton.styleFrom(backgroundColor: Palette.accent, foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9))),
      ),
    ]),
  );
}

class _CreateBanner extends StatelessWidget {
  const _CreateBanner({required this.onCreate});
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(26),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(17),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFF28203E), Color(0xFF171522), Color(0xFF171720)]),
      border: Border.all(color: const Color(0xFF453663)),
    ),
    child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(color: Palette.accent.withOpacity(0.16), borderRadius: BorderRadius.circular(20)),
          child: const Text('YOUR NEXT STORY STARTS HERE', style: TextStyle(color: Color(0xFFC9B8FF), fontSize: 9, letterSpacing: 1.1, fontWeight: FontWeight.w700))),
        const SizedBox(height: 15),
        const Text('Make something\\nworth watching.', style: TextStyle(fontSize: 27, height: 1.15, fontWeight: FontWeight.w700, letterSpacing: -0.6)),
        const SizedBox(height: 9),
        const Text('Bring your footage. Tell your story. Let’s make the cut.', style: TextStyle(color: Color(0xFFB2ACBF), fontSize: 12)),
        const SizedBox(height: 20),
        FilledButton.icon(onPressed: onCreate, icon: const Icon(Icons.add_rounded, size: 18), label: const Text('Create project'),
          style: FilledButton.styleFrom(backgroundColor: Palette.accent, foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)))),
      ])),
      if (MediaQuery.sizeOf(context).width > 720) const SizedBox(width: 210, height: 150, child: _HeroArtwork()),
    ]),
  );
}

class _HeroArtwork extends StatelessWidget {
  const _HeroArtwork();

  @override
  Widget build(BuildContext context) => Stack(alignment: Alignment.center, children: [
    Container(width: 148, height: 108, decoration: BoxDecoration(color: const Color(0xFF3B2E5E),
      borderRadius: BorderRadius.circular(13), boxShadow: [BoxShadow(color: Palette.accent.withOpacity(0.2), blurRadius: 38)]),
      transform: Matrix4.rotationZ(-0.12)),
    Container(width: 148, height: 108, decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF9B7BFF), Color(0xFF59438D)]),
      borderRadius: BorderRadius.circular(13), border: Border.all(color: const Color(0xFFB9A5FF))),
      child: const Stack(children: [
        Positioned(left: 14, top: 13, child: Icon(Icons.play_circle_fill_rounded, size: 30, color: Colors.white)),
        Positioned(right: 13, top: 15, child: Icon(Icons.auto_awesome, color: Color(0xFFE7DDFF), size: 18)),
        Positioned(left: 14, bottom: 14, child: Text('CUT  /  CREATE', style: TextStyle(fontSize: 9, letterSpacing: 1.5, fontWeight: FontWeight.w800))),
        Positioned(right: 14, bottom: 14, child: Icon(Icons.graphic_eq_rounded, color: Colors.white70)),
      ])),
  ]);
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project});
  final VideoProject project;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Editor workspace for ' + project.title + ' is coming next.'))),
    borderRadius: BorderRadius.circular(13),
    child: Container(
      decoration: BoxDecoration(color: Palette.panel, borderRadius: BorderRadius.circular(13), border: Border.all(color: Palette.line)),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AspectRatio(aspectRatio: 2.15, child: Stack(children: [
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [project.color, const Color(0xFF17151F)])))),
          Center(child: Icon(project.icon, size: 42, color: Colors.white70)),
          Positioned(right: 12, bottom: 10, child: Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(5)),
            child: Text(project.duration, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)))),
        ])),
        Padding(padding: const EdgeInsets.fromLTRB(14, 13, 14, 14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(project.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 5),
          Text(project.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Palette.muted, fontSize: 10)),
          const SizedBox(height: 12),
          Row(children: [
            const Icon(Icons.schedule_rounded, size: 12, color: Palette.muted),
            const SizedBox(width: 5),
            Text(project.updated, style: const TextStyle(color: Palette.muted, fontSize: 10)),
            const Spacer(),
            const Icon(Icons.arrow_outward_rounded, size: 14, color: Palette.muted),
          ]),
        ])),
      ]),
    ),
  );
}

class _IdeaCard extends StatelessWidget {
  const _IdeaCard({required this.idea, required this.onUse});
  final VideoIdea idea;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Palette.panel, borderRadius: BorderRadius.circular(13), border: Border.all(color: Palette.line)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 34, height: 34, decoration: BoxDecoration(color: idea.tint.withOpacity(0.14), borderRadius: BorderRadius.circular(9)),
          child: Icon(idea.icon, color: idea.tint, size: 18)),
        const Spacer(),
        Text(idea.tag.toUpperCase(), style: TextStyle(color: idea.tint, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
      ]),
      const SizedBox(height: 14),
      Text(idea.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
      const SizedBox(height: 6),
      Text(idea.description, style: const TextStyle(color: Palette.muted, fontSize: 11, height: 1.5)),
      const SizedBox(height: 14),
      TextButton(onPressed: onUse, style: TextButton.styleFrom(foregroundColor: Palette.ink, padding: EdgeInsets.zero),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Text('Start with this idea', style: TextStyle(fontSize: 11)),
          SizedBox(width: 6),
          Icon(Icons.arrow_forward_rounded, size: 14),
        ])),
    ]),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.title, {this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(children: [
    Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: -0.2)),
    const Spacer(),
    if (trailing != null) trailing!,
  ]);
}

class _NavLabel extends StatelessWidget {
  const _NavLabel(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(left: 11),
    child: Text(label, style: const TextStyle(color: Palette.muted, fontSize: 9, letterSpacing: 1.3, fontWeight: FontWeight.w700)));
}

class _NavItem extends StatelessWidget {
  const _NavItem(this.icon, this.label, this.selected, this.onTap);
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 4),
    child: Material(color: selected ? Palette.accentSoft : Colors.transparent, borderRadius: BorderRadius.circular(8),
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(8),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
          child: Row(children: [
            Icon(icon, size: 17, color: selected ? Palette.ink : Palette.muted),
            const SizedBox(width: 11),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? Palette.ink : Palette.muted)),
          ])))),
  );
}

class NewProjectDialog extends StatefulWidget {
  const NewProjectDialog({super.key, required this.onCreate});
  final void Function(String name, String format) onCreate;
  @override
  State<NewProjectDialog> createState() => _NewProjectDialogState();
}

class _NewProjectDialogState extends State<NewProjectDialog> {
  final _name = TextEditingController(text: 'Untitled project');
  String _format = 'YouTube · 16:9';

  @override
  void dispose() { _name.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Palette.raised,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Palette.line)),
    title: const Text('Create a project', style: TextStyle(fontWeight: FontWeight.w700)),
    content: SizedBox(width: 390, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('PROJECT NAME', style: TextStyle(color: Palette.muted, fontSize: 10, letterSpacing: 1)),
      const SizedBox(height: 8),
      TextField(controller: _name, autofocus: true, decoration: const InputDecoration(
        hintText: 'Give your project a name', filled: true, fillColor: Palette.bg,
        border: OutlineInputBorder(borderSide: BorderSide(color: Palette.line)),
        enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Palette.line)))),
      const SizedBox(height: 20),
      const Text('VIDEO FORMAT', style: TextStyle(color: Palette.muted, fontSize: 10, letterSpacing: 1)),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(
        value: _format, dropdownColor: Palette.raised,
        decoration: const InputDecoration(filled: true, fillColor: Palette.bg,
          border: OutlineInputBorder(borderSide: BorderSide(color: Palette.line))),
        items: const [
          DropdownMenuItem(value: 'YouTube · 16:9', child: Text('YouTube · 16:9')),
          DropdownMenuItem(value: 'Shorts / Reels · 9:16', child: Text('Shorts / Reels · 9:16')),
          DropdownMenuItem(value: 'Square · 1:1', child: Text('Square · 1:1')),
          DropdownMenuItem(value: 'Custom format', child: Text('Custom format')),
        ],
        onChanged: (value) => setState(() => _format = value ?? _format),
      ),
    ])),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(
        onPressed: () {
          final name = _name.text.trim();
          if (name.isEmpty) return;
          widget.onCreate(name, _format);
          Navigator.pop(context);
        },
        style: FilledButton.styleFrom(backgroundColor: Palette.accent, foregroundColor: Colors.white),
        child: const Text('Create project'),
      ),
    ],
  );
}

class VideoProject {
  const VideoProject(this.title, this.subtitle, this.duration, this.updated, this.color, this.icon);
  final String title, subtitle, duration, updated;
  final Color color;
  final IconData icon;
}

class VideoIdea {
  const VideoIdea(this.title, this.description, this.tag, this.icon, this.tint);
  final String title, description, tag;
  final IconData icon;
  final Color tint;
}

const _ideas = [
  VideoIdea('Build in public', 'Turn your latest coding session into a developer story with a strong beginning and payoff.',
    'Developer story', Icons.terminal_rounded, Palette.green),
  VideoIdea('The making of a project', 'Show the process behind a tool you built: the problem, the messy middle, and the final result.',
    'Behind the scenes', Icons.auto_awesome_mosaic_outlined, Palette.blue),
  VideoIdea('One-minute knowledge', 'Find one useful programming insight and shape it into a concise, energetic short-form video.',
    'Short-form', Icons.bolt_rounded, Palette.orange),
];
