class ProjectItem {
  final String id;
  final String indexLabel;
  final String drawerStack;
  final String title;
  final String category; // 'mobile' or 'web'
  final String tagline;
  final String latencyBadge;
  final String problem;
  final String architecture;
  final String tradeoff;

  const ProjectItem({
    required this.id,
    required this.indexLabel,
    required this.drawerStack,
    required this.title,
    required this.category,
    required this.tagline,
    required this.latencyBadge,
    required this.problem,
    required this.architecture,
    required this.tradeoff,
  });
}

class StudySeat {
  final String id;
  bool isOccupied;

  StudySeat({required this.id, required this.isOccupied});
}

class PortfolioData {
  static const String developerName = 'Pranjal';
  static const String brandMark = 'P_';
  static const String brandHeader = 'PRANJAL.DEV';
  static const String breadcrumbRoot = '~/pranjal-dev';
  static const String greetingLine = 'Heyy, I am';
  static const String roleSubtitle = 'App & Web Developer';
  static const String copyrightTag = '©2026 · Portfolio Fest';
  static const String email = 'sample@gmail.com';
  static const String stackLine = 'Flutter · Next.js · Node.js';
  static const String bio =
      'I build fast, scalable mobile apps and transparent web systems—from gym & '
      'study room platforms to pandit & samagri commerce.';
  static const String githubUrl = 'https://github.com';
  static const String linkedinUrl = 'https://linkedin.com';
  static const String robotMascotAsset = 'assets/images/robot_mascot.png';

  static const List<ProjectItem> projects = [
    ProjectItem(
      id: 'gym',
      indexLabel: '01 · FLUTTER + NODE.JS',
      drawerStack: 'FLUTTER · NODE.JS · POSTGRESQL',
      title: 'Gym Management App',
      category: 'mobile',
      tagline:
          'End-to-end fitness operations: QR gate check-in, subscription billing, and trainer workout plans.',
      latencyBadge: '14ms API',
      problem:
          'Local gyms relied on paper registers, causing slow morning check-ins and missed membership renewals.',
      architecture:
          'Offline-first Flutter client syncing QR attendance tokens to a Node.js REST API backed by indexed PostgreSQL tables and automated WhatsApp/push renewal reminders.',
      tradeoff:
          'Chose PostgreSQL row-level locking over NoSQL so membership billing and active pass state stay strictly transactional.',
    ),
    ProjectItem(
      id: 'pandit',
      indexLabel: '02 · NEXT.JS + EXPRESS',
      drawerStack: 'NEXT.JS · EXPRESS · RAZORPAY',
      title: 'Pandit Booking & Pooja Samagri',
      category: 'web',
      tagline:
          'Unified muhurat slot scheduling for verified pandits with curated pooja samagri kit e-commerce.',
      latencyBadge: '22ms API',
      problem:
          'Families had to coordinate priests and purchase ritual items separately across unreliable local vendors.',
      architecture:
          'Server-rendered Next.js storefront with calendar slot locking in Express and atomic Razorpay checkout bundling priest booking + samagri delivery.',
      tradeoff:
          'Implemented a 10-minute temporary slot hold during checkout to prevent double-booking during peak festival dates.',
    ),
    ProjectItem(
      id: 'study',
      indexLabel: '03 · REACT NATIVE + FIREBASE',
      drawerStack: 'REACT NATIVE · FIREBASE · TYPESCRIPT',
      title: 'Study Room Management App',
      category: 'mobile',
      tagline:
          'Live library desk occupancy grid, shift pass reservations, and student attendance analytics.',
      latencyBadge: '11ms sync',
      problem:
          'Reading rooms struggled to track real-time desk availability and half-day vs. full-day student shifts.',
      architecture:
          'Real-time Firebase listener driving a live seat occupancy grid, paired with QR desk check-in and automated shift expiry alerts.',
      tradeoff:
          'Used optimistic UI updates on seat toggles so staff see instant feedback even on weak basement Wi-Fi.',
    ),
  ];

  static const List<Map<String, String>> timeline = [
    {
      'period': '2025 — PRESENT',
      'role': 'Freelance App & Web Developer',
      'detail':
          'Shipped production management apps for local gyms, study rooms, and service marketplaces.',
    },
    {
      'period': '2024 — 2025',
      'role': 'College Tech Fest Builder & Lead',
      'detail':
          'Built event registration portals and real-time scoring dashboards handling 800+ student attendees.',
    },
  ];

  static const String mobileUiTools =
      'Flutter, React Native, Next.js, Tailwind CSS, TypeScript';
  static const String backendDataTools =
      'Node.js, Express, PostgreSQL, Firebase, Redis, Razorpay';
}