import 'package:flutter/material.dart';

import '../data/portfolio_data.dart';
import '../shared/common.dart';
import 'views.dart';

/// One "app" on the phone or one window on the desktop.
class AppDef {
  final String id;
  final String name;
  final Project? project;
  final String mark;
  final Color color;
  final IconData? glyph;

  const AppDef(this.id, this.name, {this.project, this.mark = '', this.color = accent, this.glyph});

  Widget icon({double size = 56, double radius = 16}) =>
      project != null
          ? ProjectIcon(project!, size: size, radius: radius)
          : MarkIcon(mark, color, size: size, radius: radius, icon: glyph);

  /// [open] lets a page open another app (e.g. About → Resume).
  Widget body(void Function(String id) open) {
    if (project != null) return ProjectDetail(project!);
    return switch (id) {
      'about' => AboutView(onOpen: open),
      'experience' => const ExperienceView(),
      'skills' => const SkillsView(),
      'contact' => const ContactView(),
      'resume' => const ResumeView(),
      _ => const SizedBox(),
    };
  }
}

const about = AppDef('about', 'About me', glyph: Icons.person_outline, color: Color(0xFF005FB8));
const experience = AppDef('experience', 'Experience', glyph: Icons.work_outline, color: Color(0xFF0F7B6C));
const skills = AppDef('skills', 'Skills', glyph: Icons.terminal, color: Color(0xFF3B3B3B));
const contact = AppDef('contact', 'Contact', glyph: Icons.alternate_email, color: Color(0xFF6B4FBB));
const resume = AppDef('resume', 'Resume', glyph: Icons.description_outlined, color: Color(0xFFC42B1C));

final projectApps = [for (final p in projects) AppDef('p:${p.id}', p.name, project: p)];

final allApps = <String, AppDef>{
  for (final a in [about, experience, skills, contact, resume, ...projectApps]) a.id: a,
};
