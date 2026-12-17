import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../data/portfolio_data.dart';

/// Opens an absolute URL, or a path relative to the site (e.g. the resume PDF).
Future<void> openLink(String url) async {
  final uri =
      url.startsWith('http') || url.startsWith('mailto:') || url.startsWith('tel:')
          ? Uri.parse(url)
          : Uri.base.resolve(url);
  await launchUrl(uri, mode: LaunchMode.externalApplication, webOnlyWindowName: '_blank');
}

/// A project's logo, or a coloured tile with its mark when it has none.
class ProjectIcon extends StatelessWidget {
  final Project project;
  final double size;
  final double radius;
  const ProjectIcon(this.project, {super.key, this.size = 56, this.radius = 16});

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    if (project.logo != null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: r,
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 2))],
        ),
        child: ClipRRect(
          borderRadius: r,
          child: Padding(
            padding: EdgeInsets.all(project.containLogo ? size * 0.08 : 0),
            child: Image.asset(
              project.logo!,
              fit: project.containLogo ? BoxFit.contain : BoxFit.cover,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
      );
    }
    return MarkIcon(project.mark, project.tint, size: size, radius: radius);
  }
}

class MarkIcon extends StatelessWidget {
  final String mark;
  final Color color;
  final double size;
  final double radius;
  final IconData? icon;
  const MarkIcon(this.mark, this.color, {super.key, this.size = 56, this.radius = 16, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child:
          icon != null
              ? Icon(icon, color: Colors.white, size: size * 0.5)
              : Text(mark, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: size * 0.3)),
    );
  }
}

/// Ticks once a second; used by every clock on screen.
final clockStream = Stream<DateTime>.periodic(
  const Duration(seconds: 1),
  (_) => DateTime.now(),
).asBroadcastStream(onCancel: (sub) => sub.pause(), onListen: (sub) => sub.resume());

class Clock extends StatelessWidget {
  final Widget Function(BuildContext, DateTime) builder;
  const Clock({super.key, required this.builder});

  @override
  Widget build(BuildContext context) => StreamBuilder<DateTime>(
    stream: clockStream,
    initialData: DateTime.now(),
    builder: (c, s) => builder(c, s.data ?? DateTime.now()),
  );
}

/// Lagos is UTC+1 all year.
DateTime lagosTime(DateTime now) => now.toUtc().add(const Duration(hours: 1));

/// Toronto: UTC-5, or UTC-4 from the second Sunday of March to the first Sunday of November.
DateTime torontoTime(DateTime now) {
  final utc = now.toUtc();
  DateTime nthSunday(int year, int month, int n) {
    var d = DateTime.utc(year, month, 1);
    while (d.weekday != DateTime.sunday) {
      d = d.add(const Duration(days: 1));
    }
    return d.add(Duration(days: 7 * (n - 1)));
  }

  final start = nthSunday(utc.year, 3, 2).add(const Duration(hours: 7));
  final end = nthSunday(utc.year, 11, 1).add(const Duration(hours: 6));
  final dst = utc.isAfter(start) && utc.isBefore(end);
  return utc.subtract(Duration(hours: dst ? 4 : 5));
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String hm12(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '$h:${t.minute.toString().padLeft(2, '0')}';
}

String ampm(DateTime t) => t.hour < 12 ? 'AM' : 'PM';
String dayMonth(DateTime t) => '${_days[t.weekday - 1]}, ${t.day} ${_months[t.month - 1]}';
String dmy(DateTime t) => '${t.day.toString().padLeft(2, '0')}/${t.month.toString().padLeft(2, '0')}/${t.year}';

class Weather {
  final double temp;
  final double feels;
  final int code;
  const Weather(this.temp, this.feels, this.code);

  String get label {
    if (code == 0) return 'Sunny';
    if (code <= 3) return 'Partly cloudy';
    if (code <= 48) return 'Foggy';
    if (code <= 67) return 'Rain';
    if (code <= 77) return 'Snow';
    if (code <= 82) return 'Showers';
    return 'Thunderstorms';
  }

  bool get sunny => code <= 1;
}

/// Current Lagos weather from Open-Meteo (no key needed). Null when offline.
final Future<Weather?> lagosWeather = () async {
  try {
    final res = await http
        .get(
          Uri.parse(
            'https://api.open-meteo.com/v1/forecast?latitude=6.52&longitude=3.38'
            '&current=temperature_2m,apparent_temperature,weather_code',
          ),
        )
        .timeout(const Duration(seconds: 8));
    final c = jsonDecode(res.body)['current'];
    return Weather(
      (c['temperature_2m'] as num).toDouble(),
      (c['apparent_temperature'] as num).toDouble(),
      (c['weather_code'] as num).toInt(),
    );
  } catch (_) {
    return null;
  }
}();

class Chip2 extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  const Chip2(this.text, {super.key, this.bg = const Color(0xFFE5EFFA), this.fg = const Color(0xFF004E8C)});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
    child: Text(text, style: TextStyle(fontSize: 12, color: fg, fontWeight: FontWeight.w600)),
  );
}

Chip2 statusChip(Project p) => switch (p.status) {
  ProjectStatus.inDevelopment => const Chip2('In development', bg: Color(0xFFFFF4CE), fg: Color(0xFF7A5B00)),
  ProjectStatus.live => const Chip2('Live', bg: Color(0xFFDFF6DD), fg: Color(0xFF0B5A2A)),
  ProjectStatus.openSource => const Chip2('Open source', bg: Color(0xFFEDEBF7), fg: Color(0xFF4B3A99)),
};
