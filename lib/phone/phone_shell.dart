import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../content/apps.dart';
import '../content/views.dart';
import '../data/portfolio_data.dart';
import '../shared/common.dart';

const _shadow = [Shadow(color: Color(0x99000000), blurRadius: 4, offset: Offset(0, 1))];

/// Android-style home screen shown on phones.
class PhoneShell extends StatefulWidget {
  const PhoneShell({super.key});
  @override
  State<PhoneShell> createState() => _PhoneShellState();
}

class _PhoneShellState extends State<PhoneShell> {
  final _pages = PageController();
  final _search = TextEditingController();
  int _page = 0;
  String _query = '';

  static final _page1 = [
    for (final id in [
      'sofibanque',
      'alibsa',
      'inventra',
      'rnwallet',
      'iran',
      'wemov',
      'rag',
      'flashlearner',
      'blurb',
      'iot',
    ])
      allApps['p:$id']!,
    resume,
    null, // Games folder
  ];
  static final _page2 = [
    about,
    experience,
    skills,
    contact,
    for (final id in ['patient', 'convert', 'wallpapers']) allApps['p:$id']!,
  ];

  void _open(String id) {
    final app = allApps[id];
    if (app == null) return;
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, __, ___) => PhoneAppPage(app: app, open: _open),
        transitionsBuilder: (_, anim, __, child) {
          final c = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: c,
            child: ScaleTransition(scale: Tween(begin: 0.86, end: 1.0).animate(c), child: child),
          );
        },
      ),
    );
  }

  void _openGames() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close Games',
      barrierColor: Colors.black26,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder:
          (ctx, _, __) => BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Center(
              child: Material(
                color: Colors.white.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(28),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Games', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: ink)),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final g in games)
                            SizedBox(
                              width: 88,
                              child: _AppTile(
                                allApps['p:${g.id}']!,
                                dark: true,
                                onTap: () {
                                  Navigator.pop(ctx);
                                  _open('p:${g.id}');
                                },
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );
  }

  Widget _grid(List<AppDef?> apps) => GridView(
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 4,
      mainAxisExtent: 86,
      mainAxisSpacing: 8,
    ),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    children: [
      for (final a in apps) a == null ? _GamesFolder(onTap: _openGames) : _AppTile(a, onTap: () => _open(a.id)),
    ],
  );

  Widget _results() {
    final q = _query.toLowerCase();
    final hits =
        allApps.values.where((a) {
          final p = a.project;
          final text =
              [
                a.name,
                if (p != null) ...[p.tagline, ...p.stack],
              ].join(' ').toLowerCase();
          return text.contains(q);
        }).toList();
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.94), borderRadius: BorderRadius.circular(24)),
      child:
          hits.isEmpty
              ? const Center(child: Text('No matching apps', style: TextStyle(color: muted)))
              : ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  for (final a in hits)
                    ListTile(
                      leading: a.icon(size: 40, radius: 12),
                      title: Text(a.name, style: const TextStyle(fontWeight: FontWeight.w600, color: ink)),
                      subtitle: a.project == null ? null : Text(a.project!.tagline),
                      onTap: () => _open(a.id),
                    ),
                ],
              ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _MountainWallpaper())),
          SafeArea(
            child: Column(
              children: [
                const StatusBar(dark: true),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: _SearchPill(controller: _search, onChanged: (v) => setState(() => _query = v.trim())),
                ),
                if (_query.isEmpty) ...[
                  const Padding(padding: EdgeInsets.fromLTRB(16, 14, 16, 0), child: _DualClock()),
                  if (h > 720)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Row(
                        children: [
                          Expanded(child: _ProfileWidget(onTap: () => _open('about'))),
                          const SizedBox(width: 12),
                          const Expanded(child: _WeatherWidget()),
                        ],
                      ),
                    ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: PageView(
                      controller: _pages,
                      onPageChanged: (i) => setState(() => _page = i),
                      children: [_grid(_page1), _grid(_page2)],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 2; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
                          width: i == _page ? 18 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: i == _page ? 1 : 0.55),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                    ],
                  ),
                  const _Dock(),
                ] else
                  Expanded(child: _results()),
                NavBar(
                  dark: false,
                  onHome: () {
                    _search.clear();
                    setState(() => _query = '');
                    _pages.animateToPage(0, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// An opened app: status bar, app bar, content, navigation bar.
class PhoneAppPage extends StatelessWidget {
  final AppDef app;
  final void Function(String id) open;
  const PhoneAppPage({super.key, required this.app, required this.open});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: SafeArea(
        child: Column(
          children: [
            const StatusBar(dark: true),
            SizedBox(
              height: 52,
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Back',
                    icon: const Icon(Icons.arrow_back, color: ink),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      app.name,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: ink),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (app.id == 'resume')
                    IconButton(
                      tooltip: 'Download PDF',
                      icon: const Icon(Icons.download_rounded, color: ink),
                      onPressed: () => openLink(Profile.resumePdf),
                    ),
                ],
              ),
            ),
            Expanded(child: app.body(open)),
            NavBar(dark: true, onHome: () => Navigator.of(context).popUntil((r) => r.isFirst)),
          ],
        ),
      ),
    );
  }
}

class StatusBar extends StatelessWidget {
  final bool dark;
  const StatusBar({super.key, required this.dark});

  @override
  Widget build(BuildContext context) {
    final c = dark ? ink : Colors.white;
    return SizedBox(
      height: 30,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Row(
          children: [
            Clock(
              builder: (_, t) => Text(hm12(t), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c)),
            ),
            const Spacer(),
            Icon(Icons.wifi, size: 16, color: c),
            const SizedBox(width: 4),
            Icon(Icons.signal_cellular_alt, size: 16, color: c),
            const SizedBox(width: 4),
            Icon(Icons.battery_5_bar, size: 16, color: c),
          ],
        ),
      ),
    );
  }
}

class NavBar extends StatelessWidget {
  final bool dark;
  final VoidCallback onHome;
  const NavBar({super.key, required this.dark, required this.onHome});

  @override
  Widget build(BuildContext context) {
    final c = dark ? ink : Colors.white;
    final canPop = Navigator.of(context).canPop();
    return SizedBox(
      height: 46,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            tooltip: 'Recent apps',
            onPressed: onHome,
            icon: Icon(Icons.view_week_outlined, color: c, size: 20),
          ),
          IconButton(tooltip: 'Home', onPressed: onHome, icon: Icon(Icons.crop_square_rounded, color: c, size: 22)),
          IconButton(
            tooltip: 'Back',
            onPressed: canPop ? () => Navigator.pop(context) : onHome,
            icon: Icon(Icons.arrow_back_ios_new, color: c, size: 18),
          ),
        ],
      ),
    );
  }
}

class _AppTile extends StatelessWidget {
  final AppDef app;
  final VoidCallback onTap;
  final bool dark;
  const _AppTile(this.app, {required this.onTap, this.dark = false});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        app.icon(size: 58, radius: 18),
        const SizedBox(height: 6),
        Text(
          app.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: dark ? ink : Colors.white,
            shadows: dark ? null : _shadow,
          ),
        ),
      ],
    ),
  );
}

class _GamesFolder extends StatelessWidget {
  final VoidCallback onTap;
  const _GamesFolder({required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 58,
          height: 58,
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(18),
          ),
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [for (final g in games) ProjectIcon(g, size: 19, radius: 5)],
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Games',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white, shadows: _shadow),
        ),
      ],
    ),
  );
}

class _SearchPill extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const _SearchPill({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) => Container(
    height: 52,
    padding: const EdgeInsets.symmetric(horizontal: 18),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(26)),
    child: Row(
      children: [
        const Icon(Icons.search, color: Color(0xFF3C4A59)),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            style: const TextStyle(fontSize: 15, color: ink),
            decoration: const InputDecoration(
              hintText: 'Search apps, skills, projects',
              border: InputBorder.none,
              isDense: true,
            ),
          ),
        ),
        if (controller.text.isNotEmpty)
          IconButton(
            tooltip: 'Clear search',
            icon: const Icon(Icons.close, color: Color(0xFF3C4A59)),
            onPressed: () {
              controller.clear();
              onChanged('');
            },
          )
        else
          const Icon(Icons.mic_none, color: Color(0xFF3C4A59)),
      ],
    ),
  );
}

class _DualClock extends StatelessWidget {
  const _DualClock();

  @override
  Widget build(BuildContext context) => Clock(
    builder: (_, now) {
      Widget half(String city, DateTime t, Color bg, Color fg, Color sub) => Expanded(
        child: Container(
          color: bg,
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              Text(city, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: fg)),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '${hm12(t)} ', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                    TextSpan(text: ampm(t), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
                style: TextStyle(color: fg, height: 1.15),
              ),
              Text(dayMonth(t), style: TextStyle(fontSize: 12, color: sub)),
            ],
          ),
        ),
      );
      return ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Row(
          children: [
            half('Lagos', lagosTime(now), const Color(0xFF4B45A0), Colors.white, const Color(0xFFD9D6FF)),
            half('Toronto', torontoTime(now), const Color(0xFFE4EDF8), ink, muted),
          ],
        ),
      );
    },
  );
}

class _ProfileWidget extends StatelessWidget {
  final VoidCallback onTap;
  const _ProfileWidget({required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: 0.92),
    borderRadius: BorderRadius.circular(28),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        height: 150,
        padding: const EdgeInsets.all(14),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: accent,
              child: Text('HS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
            Spacer(),
            Text(
              Profile.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: ink),
            ),
            Text(
              Profile.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: muted),
            ),
            SizedBox(height: 4),
            Row(
              children: [
                CircleAvatar(radius: 3.5, backgroundColor: Color(0xFF13A10E)),
                SizedBox(width: 5),
                Flexible(
                  child: Text(
                    'Open to work',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: Color(0xFF0B6B3A), fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _WeatherWidget extends StatelessWidget {
  const _WeatherWidget();

  @override
  Widget build(BuildContext context) => Container(
    height: 150,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: const Color(0xFF3F7FD6), borderRadius: BorderRadius.circular(28)),
    child: FutureBuilder<Weather?>(
      future: lagosWeather,
      builder: (_, s) {
        final w = s.data;
        return Stack(
          children: [
            Positioned(
              right: 0,
              top: 0,
              child: Icon(
                w == null || w.sunny ? Icons.wb_sunny_rounded : Icons.cloud_rounded,
                size: 52,
                color: w == null || w.sunny ? const Color(0xFFFFC83D) : Colors.white,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  w == null ? '--°' : '${w.temp.round()}°',
                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w600, color: Colors.white, height: 1),
                ),
                const SizedBox(height: 6),
                Text(
                  w == null ? 'Weather' : '${w.label} · feels ${w.feels.round()}°',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Color(0xFFEEF4FF)),
                ),
                const Text('Lagos', style: TextStyle(fontSize: 12, color: Color(0xFFEEF4FF))),
              ],
            ),
          ],
        );
      },
    ),
  );
}

class _Dock extends StatelessWidget {
  const _Dock();

  @override
  Widget build(BuildContext context) {
    Widget item(String label, IconData icon, Color bg, String link) => Tooltip(
      message: label,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        elevation: 3,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => openLink(link),
          child: SizedBox(width: 60, height: 60, child: Icon(icon, color: Colors.white, size: 28)),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          item('Call', Icons.call, const Color(0xFF13A454), 'tel:${Profile.phone.replaceAll(' ', '')}'),
          item('Email', Icons.mail, const Color(0xFF2F6FE0), 'mailto:${Profile.email}'),
          item('GitHub', FontAwesomeIcons.github, const Color(0xFF24292F), Profile.github),
          item('LinkedIn', FontAwesomeIcons.linkedinIn, const Color(0xFF0A66C2), Profile.linkedin),
        ],
      ),
    );
  }
}

class _MountainWallpaper extends CustomPainter {
  const _MountainWallpaper();

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    canvas.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFC7DBEE));
    canvas.drawCircle(Offset(w * 0.77, h * 0.14), w * 0.18, Paint()..color = const Color(0xFFE3EDF7));
    void ridge(List<double> ys, double base, Color c) {
      final p = Path()..moveTo(0, h);
      for (var i = 0; i < ys.length; i++) {
        p.lineTo(w * i / (ys.length - 1), h * ys[i]);
      }
      p
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(p, Paint()..color = c);
    }

    ridge([0.62, 0.45, 0.56, 0.39, 0.53, 0.47], 0, const Color(0xFF8FADC9));
    ridge([0.71, 0.62, 0.71, 0.59, 0.70, 0.64], 0, const Color(0xFF6E8FAE));
    ridge([0.83, 0.76, 0.83, 0.75, 0.82], 0, const Color(0xFF4F6F8F));
    ridge([0.92, 0.88, 0.92, 0.89], 0, const Color(0xFF3A5674));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
