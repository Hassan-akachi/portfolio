import 'package:flutter/material.dart';

/// Where a project stands. Organisation-owned apps are [inDevelopment]:
/// they show a details page only, never repo or download links.
enum ProjectStatus { live, openSource, inDevelopment }

class Project {
  final String id;
  final String name;
  final String tagline;
  final String summary;
  final List<String> highlights;
  final List<String> stack;
  final String? logo; // asset path
  final String mark; // fallback text icon
  final Color tint;
  final String? github;
  final String? download;
  final String? web;
  final String? appStore; // Apple App Store
  final ProjectStatus status;
  final bool isGame;
  final bool containLogo; // wide logos: fit inside instead of cropping

  const Project({
    required this.id,
    required this.name,
    required this.tagline,
    required this.summary,
    this.highlights = const [],
    this.stack = const [],
    this.logo,
    this.mark = '',
    this.tint = const Color(0xFF555555),
    this.github,
    this.download,
    this.web,
    this.appStore,
    this.status = ProjectStatus.openSource,
    this.isGame = false,
    this.containLogo = false,
  });

  String get statusLabel => switch (status) {
    ProjectStatus.live => 'Live',
    ProjectStatus.openSource => 'Open source',
    ProjectStatus.inDevelopment => 'In development',
  };
}

class Job {
  final String role;
  final String company;
  final String period;
  final String place;
  final List<String> points;
  const Job(this.role, this.company, this.period, this.place, this.points);
}

class SkillGroup {
  final String name;
  final IconData icon;
  final List<String> items;
  const SkillGroup(this.name, this.icon, this.items);
}

class Profile {
  static const name = 'Hassan Sorunke';
  static const title = 'Mobile & Software Engineer';
  static const headline = 'Flutter & React Native · Full-stack · IoT · Generative AI';
  static const about =
      'Computer Science engineer with production experience across mobile banking (Flutter), '
      'cross-platform development (React Native), full-stack systems, IoT infrastructure and network '
      'engineering. I have built and deployed AI-powered fintech apps with receipt scanning, serverless '
      'backends and real payment integrations, and I hold Anthropic Model Context Protocol certifications. '
      'Equally comfortable shipping Dart and Kotlin on mobile, Java and Node.js on the backend, or wiring '
      'LLMs into live applications.';
  static const location = 'Lagos, Nigeria';
  static const email = 'hassansorunke@gmail.com';
  static const phone = '+234 816 165 3200';
  static const github = 'https://github.com/Hassan-akachi';
  static const linkedin = 'https://www.linkedin.com/in/sorunke-hassan-8752ab1b6';
  static const resumePdf = 'https://drive.google.com/file/d/1ST19y93zk2zXsau6KF9xRlHEj4t3rCGU/view?usp=sharing';
  static const backendCvPdf = 'https://drive.google.com/file/d/1CdPdXholfKltZxUBoWX4mmbszOMvhryb/view?usp=sharing';
  static const education =
      'B.Sc. Computer Science & Engineering (Second Class Upper), Obafemi Awolowo University, 2019 – 2025';
  static const languages = 'English (fluent) · Yoruba (native) · Arabic (basic)';
}

const _img = 'assets/images/';

const projects = <Project>[
  Project(
    id: 'sofibanque',
    name: 'SofiBanque',
    tagline: 'Mobile banking for several countries',
    summary:
        'A mobile banking app for customers in several countries, in English and French. '
        'Customers pay by card, pay utility bills and move money, behind biometric sign-in and encrypted storage.',
    highlights: [
      'Card payments and card management',
      'Utility bills: electricity, TV, airtime and data',
      'English and French, switchable in the app',
      'Biometric sign-in, PIN, OAuth 2.0 and JWT sessions with encrypted storage',
      'Performance work for smooth payment flows on low-end Android phones',
    ],
    stack: ['Flutter', 'Dart', 'OAuth 2.0', 'Biometrics', 'JWT', 'Intl (EN/FR)', 'Clean Architecture'],
    logo: '${_img}sofibanque.png',
    download: 'https://play.google.com/store/apps/details?id=com.hyveglobal.sofibanque',
    appStore: 'https://apps.apple.com/us/app/mysofibanque/id6781171260',
    status: ProjectStatus.live,
  ),
  Project(
    id: 'alibsa',
    name: 'ALIBSA',
    tagline: 'Member & admin platform · Canada',
    summary:
        'A health-education and community app for ALIBSA (Ageing Lifestyle in Blacks and Asians), a global '
        'initiative on healthy ageing. Members read articles, join monthly health webinars and talk with '
        'researchers and peers.',
    highlights: [
      'Health webinars with video and reminders 10 minutes before each session',
      'Live meeting calls with researchers and members',
      'Article writing and publishing, with categories, comments and replies',
      'Member and admin experiences in one app, routed by role',
      'Email, OTP reset and Google sign-in through deep links',
      'Push notifications with OneSignal, light and dark themes',
    ],
    stack: ['Flutter', 'Riverpod', 'Clean Architecture', 'Hive', 'Laravel REST API', 'OneSignal', 'Deep links'],
    logo: '${_img}ALIBSA 1.png',
    containLogo: true,
    status: ProjectStatus.inDevelopment,
  ),
  Project(
    id: 'inventra',
    name: 'Inventra',
    tagline: 'Offline-first sales & inventory',
    summary:
        'A sales and inventory app for small shops. Sales never wait on the network: screens read and write a '
        'local SQLite database that syncs to Supabase through PowerSync.',
    highlights: [
      'Several shops per owner, with owner and staff roles',
      'Barcode scanning; sell by piece, pack or carton',
      'Credit and part-paid sales, PDF receipts',
      'Low-stock and expiry alerts',
      'Reports in NGN, USD, GBP, EUR and CNY with PDF/CSV export',
    ],
    stack: ['Flutter', 'Riverpod', 'SQLite', 'PowerSync', 'Supabase', 'go_router'],
    logo: '${_img}inventra_logo.png',
    github: 'https://github.com/Hassan-akachi/inventra',
    download: 'https://drive.google.com/file/d/1XFJdmb4M17gWc0aDeCFgPga6NnE80MTu/view?usp=sharing',
  ),
  Project(
    id: 'rnwallet',
    name: 'RN Wallet',
    tagline: 'AI-powered finance tracker',
    summary:
        'A personal finance app that reads receipts: Gemini Vision pulls the amount, merchant and category from '
        'a photo, so there is nothing to type.',
    highlights: [
      'Receipt scanning with Google Gemini',
      'Serverless backend on Neon Postgres',
      'Upstash Redis rate limiting per IP and per route',
      'Clerk sign-in; scheduled weekly summaries with Node-Cron',
    ],
    stack: ['React Native', 'Expo', 'Express.js', 'PostgreSQL', 'Upstash Redis', 'Clerk', 'Gemini AI'],
    logo: '${_img}rrn wallet.png',
    github: 'https://github.com/Hassan-akachi/rn_wallet',
    download: 'https://drive.google.com/file/d/1v3IfdB4nE-RjnOGJVZ9j8wuXrxxjZpXH/view?usp=drive_link',
  ),
  Project(
    id: 'iran',
    name: 'Ìran',
    tagline: 'Family tree, memories and heritage',
    summary:
        'Ìran (Yorùbá for lineage) helps a family build its tree together and keep the stories, photos, voice '
        'notes and important dates that usually get lost. Runs on Android, iOS and the web.',
    highlights: [
      'Shared family tree with a story for each person',
      'Life timelines and a migration map',
      'Family calendar: birthdays, anniversaries, remembrance days',
      'Memories by generation, family health history',
    ],
    stack: ['Flutter', 'Spring Boot', 'REST API'],
    logo: '${_img}iran.png',
    github: 'https://github.com/Hassan-akachi/iran_app',
    download: 'https://drive.google.com/file/d/1N9QNhfidBXuv8vXS5zj4bGv6V19FBRse/view?usp=drive_link',
    web: 'https://iran-5528a.web.app',
  ),
  Project(
    id: 'wemov',
    name: 'WeMov',
    tagline: 'Transport booking & seat selection',
    summary:
        'Passengers search trips, pick seats on a live seat map and book; admins manage vehicles, routes, '
        'schedules and reservations.',
    highlights: [
      'Live seat map with booked seats',
      'Admin tools for routes, schedules and reservations',
      'JWT-secured Spring Boot API on PostgreSQL',
    ],
    stack: ['Flutter', 'Spring Boot', 'JWT', 'PostgreSQL', 'Render'],
    logo: '${_img}we mov.png',
    github: 'https://github.com/Hassan-akachi/we-mov',
    download: 'https://drive.google.com/file/d/1JFIrv4gtQ89k1usutfvaq8fu_xOgdFaY/view?usp=sharing',
  ),
  Project(
    id: 'rag',
    name: 'RAG Pipeline',
    tagline: 'Chat with your own data',
    summary:
        'Two retrieval-augmented apps that answer only from your data and say "I don\'t know" otherwise: a '
        'Liverpool FC facts assistant and a chat-with-your-PDF app.',
    highlights: [
      'PDFs split into overlapping chunks and embedded into ChromaDB',
      'Top passages sent to Llama 3.2 through Ollama',
      'Source passages shown with every answer',
    ],
    stack: ['Python', 'Streamlit', 'ChromaDB', 'Ollama', 'Llama 3.2', 'Gemini embeddings'],
    mark: 'AI',
    tint: Color(0xFF6B4FBB),
    github: 'https://github.com/Hassan-akachi/rag-pipeline',
  ),
  Project(
    id: 'flashlearner',
    name: 'FlashLearner',
    tagline: 'JAMB CBT practice',
    summary: 'An exam-practice app for Nigerian students, built at Flash Learner Limited.',
    highlights: [
      'Offline-first with Hive caching',
      '30% faster load after moving to BLoC',
      'Text-to-speech for learners with reading difficulties',
    ],
    stack: ['Flutter', 'BLoC', 'Hive', 'flutter_tts'],
    logo: '${_img}flashlearner.png',
    download: 'https://play.google.com/store/apps/details?id=com.iafsawii.flashlearners.jambcbt',
    appStore: 'https://apps.apple.com/us/app/flashlearners-cbt-study/id6469225765',
    status: ProjectStatus.live,
  ),
  Project(
    id: 'blurb',
    name: 'Blurb9ja',
    tagline: 'On Google Play',
    summary: 'A Flutter app published on Google Play.',
    stack: ['Flutter'],
    logo: '${_img}Blurb9naijaLogo.png',
    download: 'https://play.google.com/store/apps/details?id=com.blurbnaija.app',
    status: ProjectStatus.live,
  ),
  Project(
    id: 'iot',
    name: 'IoT Water',
    tagline: 'Water quality monitoring',
    summary:
        'Real-time pH, turbidity, conductivity and TDS monitoring, streamed to a Blynk dashboard on mobile and web.',
    stack: ['Arduino', 'Proteus', 'Blynk'],
    mark: 'IoT',
    tint: Color(0xFF0F7B6C),
    github: 'https://github.com/Hassan-akachi/IOT-WATER-QUALITY-MONITORING-SYSTEM',
  ),
  Project(
    id: 'patient',
    name: 'Patients',
    tagline: 'Patient management (web)',
    summary: 'A full-stack patient management web application.',
    stack: ['Java', 'Spring Boot', 'Microservices'],
    mark: 'PM',
    tint: Color(0xFF2F6FE0),
    github: 'https://github.com/Hassan-akachi/patient-management',
  ),
  Project(
    id: 'convert',
    name: 'Ultimate Convert',
    tagline: 'Unit and currency converter',
    summary: 'A unit and currency converter built with Flutter.',
    stack: ['Flutter'],
    logo: '${_img}ultConvertLogo.png',
    github: 'https://github.com/Hassan-akachi/convert_unit_currency',
  ),
  Project(
    id: 'wallpapers',
    name: 'Wallpapers',
    tagline: 'Awesome wallpapers',
    summary: 'A wallpaper browsing app built with Flutter.',
    stack: ['Flutter'],
    logo: '${_img}wallpaperLogo.jpg',
    github: 'https://github.com/Hassan-akachi/wallpaper_app',
    download: 'https://github.com/Hassan-akachi/wallpaper_app/releases',
  ),
  Project(
    id: 'tesla',
    name: 'Tesla UI',
    tagline: 'Animated car app UI',
    summary: 'An animated Tesla car-control interface built in Flutter.',
    stack: ['Flutter', 'Animations'],
    logo: '${_img}tesla.jpg',
    github: 'https://github.com/Hassan-akachi/Animated-Tesla-UI-Car-App-using-Flutter',
    download: 'https://drive.google.com/file/d/19eiHk-IrO5l3PHB8M0klR-QevS202jbv/view?usp=drive_link',
    isGame: true,
  ),
  Project(
    id: 'tetris',
    name: 'Tetris',
    tagline: 'Arcade game',
    summary: 'A playable falling-blocks game built in Flutter.',
    stack: ['Flutter', 'Dart'],
    logo: '${_img}tetrisLogo.png',
    github: 'https://github.com/Hassan-akachi/tetris',
    download: 'https://drive.google.com/file/d/137iDITgPOq77nM2pPBE0jxuNuU0uz2rS/view?usp=drive_link',
    isGame: true,
  ),
  Project(
    id: 'brick',
    name: 'Brick Breaker',
    tagline: 'Arcade game',
    summary: 'A playable brick-breaking game built in Flutter.',
    stack: ['Flutter', 'Dart'],
    logo: '${_img}BrickBreakerLogo.png',
    github: 'https://github.com/Hassan-akachi/brick_breaker',
    download: 'https://drive.google.com/file/d/1gM7xeGseI89t-ap5guB1udHit2B09rBv/view?usp=drive_link',
    isGame: true,
  ),
];

List<Project> get mainProjects => projects.where((p) => !p.isGame).toList();
List<Project> get games => projects.where((p) => p.isGame).toList();

const jobs = <Job>[
  Job('Mobile & Software Engineer', 'SofiBanque', 'Dec 2025 – Present', 'Lagos, Nigeria', [
    'Cut sign-in support issues on a multi-region banking app with OAuth 2.0, biometrics, JWT sessions and encrypted storage.',
    'Shipped full i18n/l10n for 3+ language markets with zero regressions.',
    'Smoothed payment flows on low-end Android phones through profiling, API caching and state refactoring.',
  ]),
  Job('Mobile & Software Engineer', 'Flash Learner Limited', 'May 2025 – Nov 2025', 'Lagos, Nigeria', [
    'Raised engagement 25% with offline-first Hive caching.',
    'Cut load time 30% by moving from setState to BLoC and lazy-loading widgets.',
    'Added text-to-speech to the weekly challenge for learners with reading difficulties.',
  ]),
  Job('Network Engineering Intern', 'IP Express Ltd', 'Jul 2024 – Nov 2024', 'Lagos, Nigeria', [
    'Planned radio and microwave links with link budgets and Fresnel-zone checks.',
    'Diagnosed latency and routing faults with Wireshark and MikroTik WinBox.',
    'Spliced and OTDR-tested fibre to ITU standards.',
  ]),
  Job('IoT Engineering Intern', 'Innovia Labs', 'Apr 2024 – Jun 2024', 'Lagos, Nigeria', [
    'Cut prototype energy use 25% with duty-cycled Arduino and Raspberry Pi sensors.',
    'Deployed WaziCloud telemetry over MQTT, CoAP and HTTP.',
    'Made a CO₂ and flame detection system 30% more reliable through root-cause analysis.',
  ]),
  Job('Mobile Software Engineer Intern', 'O.A.U. ICT Department', 'Jul 2023 – Oct 2023', 'Osun State, Nigeria', [
    'Co-built a Flutter hostel management system that cut admin work 30%.',
    'Kept releases regression-free with 80%+ test coverage and GitHub Actions CI.',
  ]),
];

const skillGroups = <SkillGroup>[
  SkillGroup('Mobile', Icons.phone_android, [
    'Flutter',
    'Dart',
    'React Native',
    'Expo',
    'Kotlin',
    'Java',
    'Riverpod',
    'BLoC',
    'SQLite / PowerSync',
    'Offline-first',
    'i18n',
  ]),
  SkillGroup('Backend', Icons.dns_outlined, [
    'Java',
    'Spring Boot',
    'Node.js',
    'Express.js',
    'REST APIs',
    'Microservices',
    'JWT',
    'PostgreSQL',
    'Redis',
    'Docker',
    'AWS',
    'Supabase',
  ]),
  SkillGroup('AI & GenAI', Icons.auto_awesome_outlined, [
    'Claude API',
    'MCP',
    'Gemini AI',
    'RAG',
    'ChromaDB',
    'Ollama',
    'TensorFlow Lite',
    'Prompt engineering',
  ]),
  SkillGroup('IoT & Embedded', Icons.memory, [
    'Arduino',
    'Raspberry Pi',
    'Wazigate',
    'MQTT',
    'CoAP',
    'Blynk',
    'Proteus',
  ]),
  SkillGroup('Networking', Icons.router_outlined, [
    'Wireshark',
    'MikroTik',
    'OTDR',
    'Fibre splicing',
    'RF planning',
    'TCP/IP',
  ]),
  SkillGroup('Practices', Icons.checklist, ['Git', 'CI/CD', 'Testing', 'Clean Architecture', 'SOLID', 'Agile / Scrum']),
];

const certifications = <String>[
  'Anthropic: Model Context Protocol, Advanced MCP, AI Fluency',
  'Hubiquitous IoT Certification',
  'Belkasoft Digital Forensics',
  'Google Africa Developer Scholarship (Android)',
  'Udacity Nanodegree: Android Development',
];
