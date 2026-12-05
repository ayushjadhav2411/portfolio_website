import 'package:flutter/material.dart';

class ProjectItem {
  final String id;
  final String title;
  final String category;
  final String tagline;
  final String problem;
  final String solution;
  final String impactMetric;
  final List<String> techStack;
  final List<String> architectureNodes;
  final List<String> keyFeatures;
  final Color accentColor;
  final IconData icon;
  final String repoUrl;
  final String liveDemoUrl;

  const ProjectItem({
    required this.id,
    required this.title,
    required this.category,
    required this.tagline,
    required this.problem,
    required this.solution,
    required this.impactMetric,
    required this.techStack,
    required this.architectureNodes,
    required this.keyFeatures,
    required this.accentColor,
    required this.icon,
    required this.repoUrl,
    required this.liveDemoUrl,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'impact': impactMetric,
        'stack': techStack,
        'pipeline': architectureNodes,
      };
}

class SkillGroup {
  final String domain;
  final IconData icon;
  final List<String> skills;

  const SkillGroup({
    required this.domain,
    required this.icon,
    required this.skills,
  });
}

class PortfolioData {
  static const String developerName = 'Pranjal Patil-Lad';
  static const String roleTitle = 'App & Web Developer';
  static const String statusBadge = 'Available for Internships & Product Builds';
  static const String location = 'India • Full-Stack Mobile & Web';
  static const String email = 'sample.testing@devportfolio.in';
  static const String github = 'github.com/sampletesting-dev';
  static const String linkedin = 'linkedin.com/in/sampletesting-dev';
  static const String bio =
      'I engineer high-speed cross-platform mobile apps and responsive web products '
      'with clean architecture, offline-first reliability, and zero-lag user experiences.';

  static const List<Map<String, String>> highlightStats = [
    {'label': 'Production Apps', 'value': '3 Flagship'},
    {'label': 'UI Frame Target', 'value': '60 FPS'},
    {'label': 'Core Stack', 'value': 'Flutter + Web'},
    {'label': 'Architecture', 'value': 'Offline-First'},
  ];

  static const List<ProjectItem> projects = [
    ProjectItem(
      id: 'proj_gym_01',
      title: 'Gym Management App',
      category: 'Mobile & Admin Dashboard • SaaS',
      tagline: 'End-to-end member lifecycle, smart attendance, and automated fee tracking.',
      problem:
          'Local gyms relied on paper registers, leading to missed membership renewals, manual attendance errors, and zero trainer utilization tracking.',
      solution:
          'Built a unified Flutter mobile & web platform with instant QR check-ins, automated renewal alerts, workout plan assignment, and a real-time revenue dashboard.',
      impactMetric: '42% faster front-desk check-in & zero missed renewal follow-ups',
      techStack: ['Flutter', 'Dart', 'Firebase Auth', 'Cloud Firestore', 'Local Cache'],
      architectureNodes: [
        'Flutter Client (Member & Admin)',
        'State & Offline Queue Layer',
        'Firebase Auth + Security Rules',
        'Firestore Real-Time Ledger',
        'Automated Expiry Trigger',
      ],
      keyFeatures: [
        '1-tap QR member check-in with instant plan validity verification',
        'Automated fee due reminders & batch-wise revenue analytics',
        'Trainer shift planner & personalized workout/diet card builder',
        'Offline check-in sync when gym floor Wi-Fi drops',
      ],
      accentColor: Color(0xFF00E5A0),
      icon: Icons.fitness_center_rounded,
      repoUrl: 'https://github.com/sampletesting-dev/gym-management-app',
      liveDemoUrl: 'https://gym-manager-demo.web.app',
    ),
    ProjectItem(
      id: 'proj_pooja_02',
      title: 'Poojari Booking & Pooja Samagri Platform',
      category: 'Cross-Platform Marketplace • Web & App',
      tagline: 'Verified Pandit scheduling paired with one-click ritual Samagri kit delivery.',
      problem:
          'Families struggled to coordinate verified Poojaris for specific regional rituals while separately sourcing dozens of hard-to-find pooja samagri items.',
      solution:
          'Engineered a dual-flow marketplace where users book ritual-specific Poojaris by Muhurat date/language and auto-add curated Samagri kits in a single checkout.',
      impactMetric: 'Unified 2-in-1 booking + commerce flow cutting prep time by 70%',
      techStack: ['Flutter Web & App', 'REST / Cloud Functions', 'Firestore', 'Razorpay Flow'],
      architectureNodes: [
        'User App / Web Storefront',
        'Ritual & Muhurat Slot Engine',
        'Poojari Partner Dispatch App',
        'Dynamic Samagri Kit Bundler',
        'Order & Payment State Machine',
      ],
      keyFeatures: [
        'Ritual-wise Poojari discovery filtered by language, rating & Muhurat slot',
        'Auto-generated Samagri checklist bundled into 1-click doorstep kits',
        'Dedicated Poojari partner schedule manager with instant booking alerts',
        'Transparent dakshina + samagri pricing with live order tracking',
      ],
      accentColor: Color(0xFFFF9F1C),
      icon: Icons.temple_hindu_rounded,
      repoUrl: 'https://github.com/sampletesting-dev/poojari-samagri-platform',
      liveDemoUrl: 'https://poojari-connect-demo.web.app',
    ),
    ProjectItem(
      id: 'proj_study_03',
      title: 'Study Room Management App',
      category: 'Smart Space & Seat Telemetry • App & Web',
      tagline: 'Live cabin seat map, shift pass booking, and quiet-zone occupancy tracking.',
      problem:
          'Reading halls and self-study libraries suffered from seat double-booking, manual shift renewals, and students arriving to find zero vacant cabins.',
      solution:
          'Developed a visual floor-map booking system with shift-based seat reservations (Morning/Evening/Full-Day), QR entry logs, and automated locker/seat expiry.',
      impactMetric: '98% seat utilization visibility & instant mobile cabin reservation',
      techStack: ['Flutter', 'Dart', 'Interactive CustomPainter', 'Firestore', 'Cloud Messaging'],
      architectureNodes: [
        'Interactive Floor-Map UI',
        'Seat Lock & Shift Validator',
        'QR Entry & Attendance Gate',
        'Firestore Seat Matrix',
        'Auto-Release Expiry Worker',
      ],
      keyFeatures: [
        'Interactive visual seat map showing live Vacant, Reserved & Expiring cabins',
        'Flexible shift passes (Half-Day, Full-Day, Monthly) with locker add-ons',
        'QR desk check-in/out tracking total daily study hours for students',
        'Admin occupancy heatmap & automated seat release on pass expiration',
      ],
      accentColor: Color(0xFF38BDF8),
      icon: Icons.menu_book_rounded,
      repoUrl: 'https://github.com/sampletesting-dev/study-room-manager',
      liveDemoUrl: 'https://studyroom-pro-demo.web.app',
    ),
  ];

  static const List<SkillGroup> skillGroups = [
    SkillGroup(
      domain: 'Mobile & Cross-Platform',
      icon: Icons.phone_android_rounded,
      skills: ['Flutter', 'Dart', 'Material 3', 'CustomPainter', 'Offline SQLite', 'Animations'],
    ),
    SkillGroup(
      domain: 'Web & Frontend Systems',
      icon: Icons.web_rounded,
      skills: ['Flutter Web', 'Responsive Bento UI', 'HTML5 / CSS3', 'JavaScript', 'PWA'],
    ),
    SkillGroup(
      domain: 'Backend & Cloud Infrastructure',
      icon: Icons.dns_rounded,
      skills: ['Firebase Auth', 'Cloud Firestore', 'REST APIs', 'Cloud Functions', 'Node.js'],
    ),
    SkillGroup(
      domain: 'Engineering & DevOps',
      icon: Icons.terminal_rounded,
      skills: ['Git & GitHub', 'Clean Architecture', 'State Management', 'CI/CD', 'Telemetry'],
    ),
  ];
}