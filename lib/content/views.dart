import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../data/portfolio_data.dart';
import '../shared/common.dart';

const accent = Color(0xFF1F5FD1);
const ink = Color(0xFF17202B);
const muted = Color(0xFF4A5868);

const _h2 = TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: muted, letterSpacing: 0.3);
const _body = TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF2C3845));

class ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;
  const ActionButton(this.label, this.icon, this.onTap, {super.key, this.primary = false});

  @override
  Widget build(BuildContext context) {
    final style =
        primary
            ? FilledButton.styleFrom(backgroundColor: accent, minimumSize: const Size(0, 44))
            : FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE3EBFA),
              foregroundColor: const Color(0xFF17407F),
              minimumSize: const Size(0, 44),
            );
    return FilledButton.icon(onPressed: onTap, icon: Icon(icon, size: 18), label: Text(label), style: style);
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section(this.title, this.child);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text(title.toUpperCase(), style: _h2), const SizedBox(height: 8), child],
    ),
  );
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card(this.child);
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFE4E9F1)),
    ),
    child: child,
  );
}

Widget _bullets(List<String> items) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    for (final s in items)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 7, right: 10),
              child: CircleAvatar(radius: 3, backgroundColor: accent),
            ),
            Expanded(child: Text(s, style: _body)),
          ],
        ),
      ),
  ],
);

Widget _chips(List<String> items) => Wrap(
  spacing: 6,
  runSpacing: 6,
  children: [
    for (final s in items)
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFDCE3EE)),
        ),
        child: Text(s, style: const TextStyle(fontSize: 12, color: Color(0xFF2C3845))),
      ),
  ],
);

/// Scrollable page body shared by every "app".
class ContentPage extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsets padding;
  const ContentPage({super.key, required this.children, this.padding = const EdgeInsets.fromLTRB(18, 8, 18, 28)});

  @override
  Widget build(BuildContext context) => ListView(padding: padding, children: children);
}

class ProjectDetail extends StatelessWidget {
  final Project project;
  final EdgeInsets padding;
  const ProjectDetail(this.project, {super.key, this.padding = const EdgeInsets.fromLTRB(18, 8, 18, 28)});

  @override
  Widget build(BuildContext context) {
    final p = project;
    final actions = <Widget>[
      if (p.download != null)
        p.download!.contains('play.google')
            ? ActionButton('Google Play', FontAwesomeIcons.googlePlay, () => openLink(p.download!), primary: true)
            : ActionButton('Download APK', Icons.download_rounded, () => openLink(p.download!), primary: true),
      if (p.appStore != null)
        ActionButton('App Store', FontAwesomeIcons.appStoreIos, () => openLink(p.appStore!), primary: true),
      if (p.web != null)
        ActionButton('Open web app', Icons.open_in_new, () => openLink(p.web!), primary: p.download == null),
      if (p.github != null)
        ActionButton(
          'View code',
          FontAwesomeIcons.github,
          () => openLink(p.github!),
          primary: p.download == null && p.web == null,
        ),
      if (p.status == ProjectStatus.inDevelopment)
        ActionButton(
          'Ask for a demo',
          Icons.mail_outline,
          () => openLink('mailto:${Profile.email}?subject=${Uri.encodeComponent('${p.name} demo')}'),
          primary: true,
        ),
    ];
    return ContentPage(
      padding: padding,
      children: [
        Row(
          children: [
            ProjectIcon(p, size: 80, radius: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: ink)),
                  const SizedBox(height: 2),
                  Text(p.tagline, style: const TextStyle(fontSize: 13, color: muted)),
                  const SizedBox(height: 6),
                  statusChip(p),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(spacing: 8, runSpacing: 8, children: actions),
        if (p.status == ProjectStatus.inDevelopment)
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text(
              'Built for a client organisation and not in the app stores yet, so there is no public code or download.',
              style: TextStyle(fontSize: 12, color: muted),
            ),
          ),
        const SizedBox(height: 16),
        Text(p.summary, style: _body),
        if (p.highlights.isNotEmpty) _Section('What it does', _Card(_bullets(p.highlights))),
        if (p.stack.isNotEmpty) _Section('Built with', _chips(p.stack)),
      ],
    );
  }
}

class AboutView extends StatelessWidget {
  final void Function(String app)? onOpen;
  const AboutView({super.key, this.onOpen});

  @override
  Widget build(BuildContext context) => ContentPage(
    children: [
      Row(
        children: [
          const CircleAvatar(
            radius: 36,
            backgroundColor: accent,
            child: Text('HS', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(Profile.name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: ink)),
                const Text(Profile.title, style: TextStyle(fontSize: 14, color: muted)),
                const SizedBox(height: 6),
                Row(
                  children: const [
                    CircleAvatar(radius: 4, backgroundColor: Color(0xFF13A10E)),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Open to work · ${Profile.location}',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Color(0xFF0B6B3A), fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ActionButton('Resume', Icons.description_outlined, () => onOpen?.call('resume'), primary: true),
          ActionButton('Contact', Icons.mail_outline, () => onOpen?.call('contact')),
        ],
      ),
      const SizedBox(height: 16),
      const Text(Profile.headline, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: ink)),
      const SizedBox(height: 8),
      const Text(Profile.about, style: _body),
      const _Section('Education', _Card(Text(Profile.education, style: _body))),
      const _Section('Languages', Text(Profile.languages, style: _body)),
    ],
  );
}

class ExperienceView extends StatelessWidget {
  const ExperienceView({super.key});

  @override
  Widget build(BuildContext context) => ContentPage(
    children: [
      for (final j in jobs)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _Card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(j.role, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: ink)),
                const SizedBox(height: 2),
                Text(
                  '${j.company} · ${j.period}',
                  style: const TextStyle(fontSize: 13, color: accent, fontWeight: FontWeight.w600),
                ),
                Text(j.place, style: const TextStyle(fontSize: 12, color: muted)),
                const SizedBox(height: 6),
                _bullets(j.points),
              ],
            ),
          ),
        ),
    ],
  );
}

class SkillsView extends StatelessWidget {
  const SkillsView({super.key});

  @override
  Widget build(BuildContext context) => ContentPage(
    children: [
      for (final g in skillGroups)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _Card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(g.icon, size: 18, color: accent),
                    const SizedBox(width: 8),
                    Text(g.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: ink)),
                  ],
                ),
                const SizedBox(height: 10),
                _chips(g.items),
              ],
            ),
          ),
        ),
      _Section('Certifications', _Card(_bullets(certifications))),
    ],
  );
}

class ContactView extends StatelessWidget {
  const ContactView({super.key});

  @override
  Widget build(BuildContext context) {
    Widget row(IconData icon, String label, String value, String link) => ListTile(
      leading: CircleAvatar(backgroundColor: const Color(0xFFE3EBFA), child: Icon(icon, color: accent, size: 20)),
      title: Text(label, style: const TextStyle(fontSize: 12, color: muted)),
      subtitle: Text(value, style: const TextStyle(fontSize: 15, color: ink, fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.open_in_new, size: 18, color: muted),
      onTap: () => openLink(link),
    );
    return ContentPage(
      children: [
        const Text('Get in touch', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: ink)),
        const SizedBox(height: 4),
        const Text('Open to mobile (Flutter, React Native) and backend roles, remote or on-site.', style: _body),
        const SizedBox(height: 12),
        _Card(
          Column(
            children: [
              row(Icons.mail_outline, 'Email', Profile.email, 'mailto:${Profile.email}'),
              row(Icons.call_outlined, 'Phone', Profile.phone, 'tel:${Profile.phone.replaceAll(' ', '')}'),
              row(FontAwesomeIcons.linkedinIn, 'LinkedIn', 'sorunke-hassan', Profile.linkedin),
              row(FontAwesomeIcons.github, 'GitHub', 'Hassan-akachi', Profile.github),
            ],
          ),
        ),
      ],
    );
  }
}

/// The CV as a readable page, with the PDF one tap away.
class ResumeView extends StatelessWidget {
  const ResumeView({super.key});

  @override
  Widget build(BuildContext context) => ContentPage(
    children: [
      Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 760),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 12, offset: Offset(0, 3))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          Profile.name,
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Color(0xFF1F3A68)),
                        ),
                        SizedBox(height: 2),
                        Text('Software Engineer · ${Profile.headline}', style: TextStyle(fontSize: 13, color: muted)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionButton('CV (PDF)', Icons.download_rounded, () => openLink(Profile.resumePdf), primary: true),
                  ActionButton('Backend CV (PDF)', Icons.download_rounded, () => openLink(Profile.backendCvPdf)),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(color: Color(0xFFC8102E), thickness: 1.5),
              const SizedBox(height: 8),
              const Text(Profile.about, style: _body),
              _Section(
                'Experience',
                Column(
                  children: [
                    for (final j in jobs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${j.role} · ${j.company}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1F3A68),
                              ),
                            ),
                            Text('${j.period} · ${j.place}', style: const TextStyle(fontSize: 12, color: muted)),
                            _bullets(j.points),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              _Section('Projects', _bullets([for (final p in mainProjects) '${p.name}: ${p.tagline}'])),
              _Section(
                'Skills',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final g in skillGroups)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: '${g.name}: ', style: const TextStyle(fontWeight: FontWeight.w700)),
                              TextSpan(text: g.items.join(' · ')),
                            ],
                          ),
                          style: _body,
                        ),
                      ),
                  ],
                ),
              ),
              const _Section('Education', Text(Profile.education, style: _body)),
              _Section('Certifications', _bullets(certifications)),
            ],
          ),
        ),
      ),
    ],
  );
}
