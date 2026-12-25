import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../content/apps.dart';
import '../content/views.dart';
import '../data/portfolio_data.dart';
import '../shared/common.dart';

const _winBlue = Color(0xFF005FB8);
const _explorerId = 'explorer';
const _taskbarH = 48.0;

class _Win {
  final String id;
  Offset pos;
  Size size;
  bool minimized = false;
  bool maximized = false;
  _Win(this.id, this.pos, this.size);
}

/// Windows 11-style desktop shown on wide screens.
class WindowsDesktop extends StatefulWidget {
  const WindowsDesktop({super.key});
  @override
  State<WindowsDesktop> createState() => _WindowsDesktopState();
}

class _WindowsDesktopState extends State<WindowsDesktop> {
  final List<_Win> _wins = []; // last = top
  bool _startOpen = false;
  bool _toast = true;
  String? _selectedIcon;
  String _selectedProject = projects.first.id;
  int _cascade = 0;
  DateTime _lastIconTap = DateTime(0);

  /// Click selects; a second click within 500 ms (a double-click) opens.
  /// Uses plain taps so a slow double-click still works on the web.
  void _iconTap(String id, VoidCallback open) {
    final now = DateTime.now();
    final again = _selectedIcon == id && now.difference(_lastIconTap) < const Duration(milliseconds: 500);
    _lastIconTap = now;
    if (again) {
      setState(() => _selectedIcon = null);
      open();
    } else {
      setState(() => _selectedIcon = id);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_wins.isEmpty) _open(_explorerId);
  }

  Size get _screen => MediaQuery.sizeOf(context);

  String _title(String id) => id == _explorerId ? 'Projects' : allApps[id]!.name;

  Widget _icon(String id, double size) =>
      id == _explorerId
          ? Icon(Icons.folder, color: const Color(0xFFF2B632), size: size)
          : allApps[id]!.icon(size: size, radius: size * 0.25);

  void _open(String id) {
    setState(() {
      _startOpen = false;
      final existing = _wins.where((w) => w.id == id).firstOrNull;
      if (existing != null) {
        existing.minimized = false;
        _wins
          ..remove(existing)
          ..add(existing);
        return;
      }
      final s = _screen;
      final avail = Size(s.width, s.height - _taskbarH);
      final size =
          id == _explorerId
              ? Size(math.min(1040, avail.width - 160), math.min(720, avail.height - 40))
              : Size(math.min(760, avail.width - 120), math.min(640, avail.height - 40));
      final base = id == _explorerId ? const Offset(130, 24) : Offset(200.0 + 30 * _cascade, 40.0 + 30 * _cascade);
      if (id != _explorerId) _cascade = (_cascade + 1) % 6;
      final pos = Offset(
        base.dx.clamp(0, math.max(0, avail.width - size.width)).toDouble(),
        base.dy.clamp(0, math.max(0, avail.height - size.height)).toDouble(),
      );
      _wins.add(_Win(id, pos, size));
    });
  }

  void _focus(_Win w) {
    if (_wins.last == w && !_startOpen) return;
    setState(() {
      _startOpen = false;
      _wins
        ..remove(w)
        ..add(w);
    });
  }

  void _close(_Win w) => setState(() => _wins.remove(w));

  void _taskbarTap(String id) {
    final w = _wins.where((w) => w.id == id).firstOrNull;
    if (w == null) return _open(id);
    setState(() {
      _startOpen = false;
      if (!w.minimized && _wins.last == w) {
        w.minimized = true;
      } else {
        w.minimized = false;
        _wins
          ..remove(w)
          ..add(w);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = _screen;
    final desk = Size(s.width, s.height - _taskbarH);
    return Scaffold(
      body: DefaultTextStyle(
        style: const TextStyle(fontFamily: 'Inter', color: Color(0xFF1B1B1B), fontSize: 13),
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap:
                    () => setState(() {
                      _startOpen = false;
                      _selectedIcon = null;
                    }),
                child: const CustomPaint(painter: _BloomWallpaper()),
              ),
            ),
            Positioned(left: 8, top: 8, bottom: _taskbarH + 8, child: _desktopIcons()),
            for (final w in _wins)
              if (!w.minimized) _window(w, desk),
            if (_toast)
              Positioned(
                right: 16,
                bottom: _taskbarH + 16,
                child: _Toast(
                  onClose: () => setState(() => _toast = false),
                  onOpen: (id) {
                    setState(() => _toast = false);
                    _open(id);
                  },
                ),
              ),
            if (_startOpen)
              Positioned(
                bottom: _taskbarH + 12,
                left: 0,
                right: 0,
                child: Center(
                  child: _StartMenu(
                    maxHeight: desk.height - 24,
                    onOpen: _open,
                    onPower:
                        () => setState(() {
                          _wins.clear();
                          _startOpen = false;
                        }),
                  ),
                ),
              ),
            Positioned(left: 0, right: 0, bottom: 0, height: _taskbarH, child: _taskbar()),
          ],
        ),
      ),
    );
  }

  Widget _desktopIcons() {
    final items = <(String, String, Widget, VoidCallback)>[
      ('about', 'About me', about.icon(size: 40, radius: 8), () => _open('about')),
      (_explorerId, 'Projects', const Icon(Icons.folder, color: Color(0xFFF2B632), size: 46), () => _open(_explorerId)),
      ('resume', 'Resume.pdf', resume.icon(size: 40, radius: 8), () => _open('resume')),
      ('experience', 'Experience', experience.icon(size: 40, radius: 8), () => _open('experience')),
      ('skills', 'Skills', skills.icon(size: 40, radius: 8), () => _open('skills')),
      (
        'github',
        'GitHub',
        const MarkIcon('', Color(0xFF24292F), size: 40, radius: 8, icon: FontAwesomeIcons.github),
        () => openLink(Profile.github),
      ),
      (
        'linkedin',
        'LinkedIn',
        const MarkIcon('', Color(0xFF0A66C2), size: 40, radius: 8, icon: FontAwesomeIcons.linkedinIn),
        () => openLink(Profile.linkedin),
      ),
      ('contact', 'Contact', contact.icon(size: 40, radius: 8), () => _open('contact')),
    ];
    return SingleChildScrollView(
      child: Column(
        children: [
          for (final (id, label, icon, open) in items)
            Tooltip(
              message: 'Double-click to open',
              waitDuration: const Duration(milliseconds: 800),
              child: GestureDetector(
                onTap: () => _iconTap(id, open),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Container(
                    width: 84,
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                    decoration: BoxDecoration(
                      color: _selectedIcon == id ? Colors.white.withValues(alpha: 0.22) : Colors.transparent,
                      border: Border.all(color: _selectedIcon == id ? Colors.white54 : Colors.transparent),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Column(
                      children: [
                        SizedBox(height: 46, child: Center(child: icon)),
                        const SizedBox(height: 4),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            shadows: [Shadow(color: Colors.black87, blurRadius: 3, offset: Offset(0, 1))],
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
  }

  Widget _window(_Win w, Size desk) {
    final rect = w.maximized ? Offset.zero & desk : w.pos & w.size;
    final active = _wins.last == w;
    return Positioned.fromRect(
      key: ValueKey(w.id),
      rect: rect,
      child: Listener(
        onPointerDown: (_) => _focus(w),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF3F3F3),
            borderRadius: BorderRadius.circular(w.maximized ? 0 : 8),
            border: Border.all(color: active ? const Color(0x33000000) : const Color(0x22000000)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: active ? 0.4 : 0.22),
                blurRadius: active ? 40 : 20,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Column(
                children: [
                  _titleBar(w, active, desk),
                  Expanded(
                    child: Material(
                      color: const Color(0xFFF6F7FB),
                      child:
                          w.id == _explorerId
                              ? _Explorer(
                                selected: _selectedProject,
                                wide: rect.width > 820,
                                onSelect: (id) => setState(() => _selectedProject = id),
                                onOpen: _open,
                              )
                              : allApps[w.id]!.body(_open),
                    ),
                  ),
                ],
              ),
              if (!w.maximized)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.resizeDownRight,
                    child: GestureDetector(
                      onPanUpdate:
                          (d) => setState(() {
                            w.size = Size(
                              (w.size.width + d.delta.dx).clamp(380, desk.width - w.pos.dx).toDouble(),
                              (w.size.height + d.delta.dy).clamp(280, desk.height - w.pos.dy).toDouble(),
                            );
                          }),
                      child: const SizedBox(width: 18, height: 18),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _titleBar(_Win w, bool active, Size desk) {
    Widget btn(String tip, Widget icon, VoidCallback onTap, {bool close = false}) => _HoverButton(
      tooltip: tip,
      hover: close ? const Color(0xFFC42B1C) : const Color(0x14000000),
      hoverFg: close ? Colors.white : null,
      onTap: onTap,
      width: 46,
      height: 36,
      child: icon,
    );
    return GestureDetector(
      onPanUpdate: (d) {
        if (w.maximized) return;
        setState(() {
          w.pos = Offset(
            (w.pos.dx + d.delta.dx).clamp(-w.size.width + 120, desk.width - 120).toDouble(),
            (w.pos.dy + d.delta.dy).clamp(0, desk.height - 36).toDouble(),
          );
        });
      },
      onDoubleTap: () => setState(() => w.maximized = !w.maximized),
      child: Container(
        height: 36,
        color: active ? const Color(0xFFE9EEF6) : const Color(0xFFF0F0F0),
        padding: const EdgeInsets.only(left: 12),
        child: Row(
          children: [
            _icon(w.id, 16),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                w.id == _explorerId ? 'Projects' : _title(w.id),
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: active ? const Color(0xFF1B1B1B) : const Color(0xFF8A8A8A)),
              ),
            ),
            btn('Minimise', const Icon(Icons.remove, size: 16), () => setState(() => w.minimized = true)),
            btn(
              w.maximized ? 'Restore' : 'Maximise',
              Icon(w.maximized ? Icons.filter_none : Icons.crop_square, size: 14),
              () => setState(() => w.maximized = !w.maximized),
            ),
            btn('Close', const Icon(Icons.close, size: 16), () => _close(w), close: true),
          ],
        ),
      ),
    );
  }

  Widget _taskbar() {
    final pinned = <(String, Widget)>[
      (_explorerId, const Icon(Icons.folder, color: Color(0xFFF2B632), size: 26)),
      ('about', about.icon(size: 24, radius: 6)),
      ('resume', resume.icon(size: 24, radius: 6)),
      ('experience', experience.icon(size: 24, radius: 6)),
      ('skills', skills.icon(size: 24, radius: 6)),
      ('contact', contact.icon(size: 24, radius: 6)),
    ];
    final openIds = _wins.map((w) => w.id).toSet();
    final extra = _wins.where((w) => !pinned.any((p) => p.$1 == w.id)).map((w) => (w.id, _icon(w.id, 24)));
    final top = _wins.where((w) => !w.minimized).lastOrNull?.id;

    Widget item(String id, Widget icon) {
      final isOpen = openIds.contains(id);
      final isTop = id == top;
      return _HoverButton(
        tooltip: _title(id),
        onTap: () => _taskbarTap(id),
        width: 44,
        height: 40,
        background: isTop ? Colors.white.withValues(alpha: 0.1) : null,
        child: Stack(
          alignment: Alignment.center,
          children: [
            icon,
            Positioned(
              bottom: 1,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: isTop ? 16 : (isOpen ? 6 : 0),
                height: 3,
                decoration: BoxDecoration(
                  color: isTop ? const Color(0xFF7FBAFF) : Colors.white70,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xE0202020),
            border: Border(top: BorderSide(color: Color(0x14FFFFFF))),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              const SizedBox(width: 220, child: _TaskbarWeather()),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _HoverButton(
                      tooltip: 'Start',
                      onTap: () => setState(() => _startOpen = !_startOpen),
                      width: 44,
                      height: 40,
                      background: _startOpen ? Colors.white.withValues(alpha: 0.1) : null,
                      child: const _StartGlyph(),
                    ),
                    _HoverButton(
                      tooltip: 'Search',
                      onTap: () => setState(() => _startOpen = true),
                      width: 44,
                      height: 40,
                      child: const Icon(Icons.search, color: Colors.white, size: 22),
                    ),
                    for (final (id, icon) in pinned) item(id, icon),
                    for (final (id, icon) in extra) item(id, icon),
                  ],
                ),
              ),
              SizedBox(
                width: 220,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Icon(Icons.wifi, color: Colors.white, size: 16),
                    const SizedBox(width: 10),
                    const Icon(Icons.volume_up_outlined, color: Colors.white, size: 16),
                    const SizedBox(width: 10),
                    const Icon(Icons.battery_5_bar, color: Colors.white, size: 16),
                    const SizedBox(width: 14),
                    Flexible(
                      child: Clock(
                        builder:
                            (_, t) => Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${hm12(t)} ${ampm(t)}',
                                  style: const TextStyle(color: Colors.white, fontSize: 12),
                                ),
                                Text(dmy(t), style: const TextStyle(color: Colors.white, fontSize: 12)),
                              ],
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HoverButton extends StatefulWidget {
  final String tooltip;
  final VoidCallback onTap;
  final Widget child;
  final double width;
  final double height;
  final Color hover;
  final Color? hoverFg;
  final Color? background;
  const _HoverButton({
    required this.tooltip,
    required this.onTap,
    required this.child,
    required this.width,
    required this.height,
    this.hover = const Color(0x1AFFFFFF),
    this.hoverFg,
    this.background,
  });

  @override
  State<_HoverButton> createState() => _HoverButtonState();
}

class _HoverButtonState extends State<_HoverButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: widget.tooltip,
    waitDuration: const Duration(milliseconds: 500),
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Semantics(
        button: true,
        label: widget.tooltip,
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            width: widget.width,
            height: widget.height,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              color: _hover ? widget.hover : (widget.background ?? Colors.transparent),
              borderRadius: BorderRadius.circular(4),
            ),
            child: IconTheme.merge(
              data: IconThemeData(color: _hover ? widget.hoverFg : null),
              child: Center(child: widget.child),
            ),
          ),
        ),
      ),
    ),
  );
}

class _StartGlyph extends StatelessWidget {
  const _StartGlyph();
  @override
  Widget build(BuildContext context) {
    Widget sq(Color c) =>
        Container(width: 10, height: 10, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2)));
    return SizedBox(
      width: 22,
      height: 22,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [sq(const Color(0xFF4CC2FF)), sq(const Color(0xFF3A96DD))],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [sq(const Color(0xFF3A96DD)), sq(const Color(0xFF0F6CBD))],
          ),
        ],
      ),
    );
  }
}

class _TaskbarWeather extends StatelessWidget {
  const _TaskbarWeather();
  @override
  Widget build(BuildContext context) => FutureBuilder<Weather?>(
    future: lagosWeather,
    builder: (_, s) {
      final w = s.data;
      if (w == null) return const SizedBox();
      return Row(
        children: [
          Icon(
            w.sunny ? Icons.wb_sunny_rounded : Icons.cloud_rounded,
            color: w.sunny ? const Color(0xFFFFC83D) : Colors.white,
            size: 22,
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${w.temp.round()}°C',
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              Text('${w.label} · Lagos', style: const TextStyle(color: Color(0xFFCFCFCF), fontSize: 12)),
            ],
          ),
        ],
      );
    },
  );
}

class _Explorer extends StatefulWidget {
  final String selected;
  final bool wide;
  final ValueChanged<String> onSelect;
  final void Function(String id) onOpen;
  const _Explorer({required this.selected, required this.wide, required this.onSelect, required this.onOpen});

  @override
  State<_Explorer> createState() => _ExplorerState();
}

class _ExplorerState extends State<_Explorer> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final q = _q.toLowerCase();
    final list =
        projects
            .where((p) => q.isEmpty || '${p.name} ${p.tagline} ${p.stack.join(' ')}'.toLowerCase().contains(q))
            .toList();
    final sel = projects.firstWhere((p) => p.id == widget.selected);

    return Column(
      children: [
        Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: const BoxDecoration(
            color: Color(0xFFF9F9F9),
            border: Border(bottom: BorderSide(color: Color(0xFFE5E5E5))),
          ),
          child: Row(
            children: [
              const Icon(Icons.arrow_back, size: 16, color: Color(0xFF8A8A8A)),
              const SizedBox(width: 14),
              const Icon(Icons.arrow_forward, size: 16, color: Color(0xFF8A8A8A)),
              const SizedBox(width: 14),
              Expanded(
                child: Container(
                  height: 30,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.computer, size: 14, color: Color(0xFF5E5E5E)),
                      SizedBox(width: 8),
                      Text('This PC  ›  Hassan Sorunke  ›  '),
                      Text('Projects', style: TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 220,
                height: 30,
                child: TextField(
                  onChanged: (v) => setState(() => _q = v.trim()),
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Search Projects',
                    prefixIcon: const Icon(Icons.search, size: 16),
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.wide) _navPane(),
              Expanded(
                child: GridView.extent(
                  maxCrossAxisExtent: 124,
                  padding: const EdgeInsets.all(12),
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  childAspectRatio: 0.9,
                  children: [
                    for (final p in list)
                      _ExplorerTile(
                        project: p,
                        selected: p.id == widget.selected,
                        onTap: () => widget.onSelect(p.id),
                        onOpen: () => widget.onOpen('p:${p.id}'),
                      ),
                  ],
                ),
              ),
              if (widget.wide)
                Container(
                  width: 330,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFBFBFB),
                    border: Border(left: BorderSide(color: Color(0xFFE5E5E5))),
                  ),
                  child: ProjectDetail(sel, key: ValueKey(sel.id), padding: const EdgeInsets.fromLTRB(18, 18, 18, 24)),
                ),
            ],
          ),
        ),
        Container(
          height: 26,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.centerLeft,
          decoration: const BoxDecoration(
            color: Color(0xFFF9F9F9),
            border: Border(top: BorderSide(color: Color(0xFFE5E5E5))),
          ),
          child: Text(
            '${list.length} items  ·  1 item selected  ·  double-click to open',
            style: const TextStyle(fontSize: 12, color: Color(0xFF5E5E5E)),
          ),
        ),
      ],
    );
  }

  Widget _navPane() {
    final items = <(String, IconData, String?)>[
      ('About me', Icons.person_outline, 'about'),
      ('Experience', Icons.work_outline, 'experience'),
      ('Projects', Icons.folder_outlined, null),
      ('Skills', Icons.terminal, 'skills'),
      ('Resume.pdf', Icons.description_outlined, 'resume'),
      ('Contact', Icons.alternate_email, 'contact'),
    ];
    return Container(
      width: 186,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: const BoxDecoration(border: Border(right: BorderSide(color: Color(0xFFE5E5E5)))),
      child: Column(
        children: [
          for (final (label, icon, id) in items)
            Material(
              color: id == null ? const Color(0xFFE5E5E5) : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
              child: InkWell(
                borderRadius: BorderRadius.circular(4),
                onTap: id == null ? null : () => widget.onOpen(id),
                child: SizedBox(
                  height: 34,
                  child: Row(
                    children: [
                      Container(
                        width: 3,
                        height: 16,
                        decoration: BoxDecoration(
                          color: id == null ? _winBlue : Colors.transparent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Icon(icon, size: 16, color: const Color(0xFF3B3B3B)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          label,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontWeight: id == null ? FontWeight.w600 : FontWeight.w400),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ExplorerTile extends StatefulWidget {
  final Project project;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onOpen;
  const _ExplorerTile({required this.project, required this.selected, required this.onTap, required this.onOpen});

  @override
  State<_ExplorerTile> createState() => _ExplorerTileState();
}

class _ExplorerTileState extends State<_ExplorerTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    onEnter: (_) => setState(() => _hover = true),
    onExit: (_) => setState(() => _hover = false),
    child: GestureDetector(
      onTap: widget.onTap,
      onDoubleTap: widget.onOpen,
      child: Container(
        decoration: BoxDecoration(
          color: widget.selected ? const Color(0xFFCCE4F7) : (_hover ? const Color(0xFFE5F1FB) : Colors.transparent),
          border: Border.all(color: widget.selected ? const Color(0xFF99C9EF) : Colors.transparent),
          borderRadius: BorderRadius.circular(6),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ProjectIcon(widget.project, size: 56, radius: 12),
            const SizedBox(height: 8),
            Text(
              widget.project.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    ),
  );
}

class _StartMenu extends StatefulWidget {
  final double maxHeight;
  final void Function(String id) onOpen;
  final VoidCallback onPower;
  const _StartMenu({required this.maxHeight, required this.onOpen, required this.onPower});

  @override
  State<_StartMenu> createState() => _StartMenuState();
}

class _StartMenuState extends State<_StartMenu> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final apps =
        [
          ...projectApps,
          about,
          experience,
          skills,
          resume,
          contact,
        ].where((a) => _q.isEmpty || a.name.toLowerCase().contains(_q.toLowerCase())).toList();

    Widget rec(String title, String sub, Widget icon, VoidCallback onTap) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      hoverColor: Colors.white10,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            icon,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  Text(sub, style: const TextStyle(color: Color(0xFFB5B5B5), fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
        child: Container(
          width: 640,
          constraints: BoxConstraints(maxHeight: math.min(720, widget.maxHeight)),
          decoration: BoxDecoration(
            color: const Color(0xF0242424),
            border: Border.all(color: const Color(0xFF3A3A3A)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 28, 32, 0),
                  child: TextField(
                    autofocus: true,
                    onChanged: (v) => setState(() => _q = v.trim()),
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search for apps, skills and projects',
                      hintStyle: const TextStyle(color: Color(0xFFC5C5C5)),
                      prefixIcon: const Icon(Icons.search, color: Color(0xFFC5C5C5), size: 18),
                      filled: true,
                      fillColor: const Color(0xFF1C1C1C),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(color: Color(0xFF3A3A3A)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(color: Color(0xFF4CC2FF)),
                      ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(32, 20, 32, 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Pinned',
                      style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                Flexible(
                  child: GridView.count(
                    crossAxisCount: 6,
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                    childAspectRatio: 1.05,
                    children: [
                      for (final a in apps)
                        InkWell(
                          onTap: () => widget.onOpen(a.id),
                          hoverColor: Colors.white10,
                          borderRadius: BorderRadius.circular(4),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              a.icon(size: 36, radius: 8),
                              const SizedBox(height: 8),
                              Text(
                                a.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                if (_q.isEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.fromLTRB(32, 14, 32, 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Recommended',
                        style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Row(
                      children: [
                        Expanded(
                          child: rec(
                            'Hassan_Sorunke_CV.pdf',
                            'Mobile & full-stack CV',
                            const MarkIcon('PDF', Color(0xFFC42B1C), size: 32, radius: 6),
                            () => openLink(Profile.resumePdf),
                          ),
                        ),
                        Expanded(
                          child: rec(
                            'Hassan_Sorunke_Backend_CV.pdf',
                            'Backend CV',
                            const MarkIcon('PDF', Color(0xFFC42B1C), size: 32, radius: 6),
                            () => openLink(Profile.backendCvPdf),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Row(
                      children: [
                        Expanded(
                          child: rec(
                            'ALIBSA',
                            'Health community · in development',
                            allApps['p:alibsa']!.icon(size: 32, radius: 6),
                            () => widget.onOpen('p:alibsa'),
                          ),
                        ),
                        Expanded(
                          child: rec(
                            'SofiBanque',
                            'Mobile banking · App Store & Google Play',
                            allApps['p:sofibanque']!.icon(size: 32, radius: 6),
                            () => widget.onOpen('p:sofibanque'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Container(
                  height: 60,
                  color: const Color(0xFF1C1C1C),
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => widget.onOpen('about'),
                        borderRadius: BorderRadius.circular(4),
                        child: const Padding(
                          padding: EdgeInsets.all(6),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: _winBlue,
                                child: Text(
                                  'HS',
                                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(Profile.name, style: TextStyle(color: Colors.white, fontSize: 13)),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Close all windows',
                        onPressed: widget.onPower,
                        icon: const Icon(Icons.power_settings_new, color: Colors.white, size: 20),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Toast extends StatelessWidget {
  final VoidCallback onClose;
  final void Function(String id) onOpen;
  const _Toast({required this.onClose, required this.onOpen});

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFFF9F9F9),
    elevation: 12,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      width: 350,
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: _winBlue,
            child: Text('HS', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(Profile.name, style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                const Text(
                  'Mobile and software engineer. Open to Flutter, React Native and backend roles.',
                  style: TextStyle(color: Color(0xFF3B3B3B), height: 1.4),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    FilledButton(
                      onPressed: () => onOpen('resume'),
                      style: FilledButton.styleFrom(
                        backgroundColor: _winBlue,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        visualDensity: VisualDensity.compact,
                      ),
                      child: const Text('Open resume'),
                    ),

                    OutlinedButton(
                      onPressed: () => onOpen('contact'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF1B1B1B),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        visualDensity: VisualDensity.compact,
                      ),
                      child: const Text('Contact'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Dismiss',
            onPressed: onClose,
            icon: const Icon(Icons.close, size: 16),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    ),
  );
}

class _BloomWallpaper extends CustomPainter {
  const _BloomWallpaper();

  @override
  void paint(Canvas canvas, Size s) {
    final rect = Offset.zero & s;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0.24, 0.16),
          radius: 0.95,
          colors: [Color(0xFF4C8DF6), Color(0xFF1F5FD1), Color(0xFF0C2F78), Color(0xFF071A45)],
          stops: [0, 0.3, 0.62, 1],
        ).createShader(rect),
    );
    // Petals, scaled from a 1440×852 design.
    canvas.save();
    canvas.scale(s.width / 1440, s.height / 852);
    void petal(List<double> pts, Color c) {
      final p =
          Path()
            ..moveTo(pts[0], pts[1])
            ..cubicTo(pts[2], pts[3], pts[4], pts[5], pts[6], pts[7])
            ..cubicTo(pts[8], pts[9], pts[10], pts[11], pts[0], pts[1])
            ..close();
      canvas.drawPath(p, Paint()..color = c.withValues(alpha: 0.5));
    }

    petal([560, 700, 700, 420, 980, 380, 1120, 520, 980, 470, 800, 520], const Color(0xFF8FBAFF));
    petal([620, 720, 760, 520, 1040, 500, 1200, 640, 1040, 600, 860, 640], const Color(0xFFB9D4FF));
    petal([700, 500, 820, 300, 1020, 260, 1160, 360, 1020, 340, 860, 380], const Color(0xFF6AA2FF));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
