import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/telemetry_engine.dart';
import '../data/portfolio_data.dart';
import '../widgets/project_drawer.dart';
import '../widgets/xray_machine_view.dart';

class DashboardScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const DashboardScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _topEmailCopied = false;
  bool _cardEmailCopied = false;

  void _copyEmail({required bool isTopButton}) {
    Clipboard.setData(const ClipboardData(text: PortfolioData.email));
    TelemetryEngine.instance.logEvent(
      'CLIPBOARD: copied ${PortfolioData.email}',
    );
    setState(() {
      if (isTopButton) {
        _topEmailCopied = true;
      } else {
        _cardEmailCopied = true;
      }
    });
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      setState(() {
        if (isTopButton) {
          _topEmailCopied = false;
        } else {
          _cardEmailCopied = false;
        }
      });
    });
  }

  void _openProjectDrawer(ProjectItem project) {
    TelemetryEngine.instance.setDrawerProject(project.id);
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Project Architecture Drawer',
      barrierColor: const Color(0xFF09100C).withAlpha(178),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => ProjectDetailDrawer(project: project),
      transitionBuilder: (_, anim, __, child) {
        final slide = Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic));
        return SlideTransition(position: slide, child: child);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkMode;
    final bgSurface =
        isDark ? const Color(0xFF0E1511) : const Color(0xFFF4FBF4);
    final telemetry = TelemetryEngine.instance;

    return ListenableBuilder(
      listenable: telemetry,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: bgSurface,
          body: Stack(
            children: [
              // .tech-stage Ambient Radial Glows + 40px Grid
              Positioned.fill(
                child: CustomPaint(
                  painter: _TechStagePainter(isDarkMode: isDark),
                ),
              ),

              // Main Workspace Column
              Column(
                children: [
                  _buildTopCommandBar(isDark, telemetry),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal:
                            MediaQuery.of(context).size.width >= 1024 ? 24 : 16,
                        vertical:
                            MediaQuery.of(context).size.width >= 1024 ? 24 : 16,
                      ),
                      child: Column(
                        children: [
                          // CTRL+B INLINE BACKEND / MACHINE INSPECTOR
                          if (telemetry.backendMode) ...[
                            XrayMachineView(isDarkMode: isDark),
                            const SizedBox(height: 24),
                          ],

                          // Active Tab Panel
                          _buildActiveTabPanel(isDark, telemetry),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopCommandBar(bool isDark, TelemetryEngine telemetry) {
    final primary = isDark ? const Color(0xFF4EDEA3) : const Color(0xFF006C49);
    final onPrimary = isDark ? const Color(0xFF003824) : Colors.white;
    final onSurface =
        isDark ? const Color(0xFFDDE4DD) : const Color(0xFF161D19);
    final onSurfaceVariant =
        isDark ? const Color(0xFFBBCABF) : const Color(0xFF3C4A42);
    final outlineVariant =
        isDark ? const Color(0xFF3C4A42) : const Color(0xFFBBCABF);
    final screenW = MediaQuery.of(context).size.width;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: EdgeInsets.symmetric(
            horizontal: screenW >= 1024 ? 40 : 20,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: (isDark
                    ? const Color(0xFF0E1511)
                    : const Color(0xFFF4FBF4))
                .withAlpha(isDark ? 90 : 120),
            border: Border(
              bottom: BorderSide(color: outlineVariant.withAlpha(153)),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left: P_ Square Badge + ~/pranjal-dev/<tab> Breadcrumb
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      PortfolioData.brandMark,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: onPrimary,
                      ),
                    ),
                  ),
                  if (screenW >= 1200) ...[
                    const SizedBox(width: 12),
                    Text(
                      '${PortfolioData.breadcrumbRoot}/${telemetry.activeTabKey}',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),

              // Center: Crystal Glass Navigation Tabs
              Flexible(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      TelemetryEngine.tabLabels.length,
                      (index) {
                        final isActive = telemetry.activeTabIndex == index;
                        return Padding(
                          padding: EdgeInsets.only(
                            right: index == TelemetryEngine.tabLabels.length - 1
                                ? 0
                                : 8,
                          ),
                          child: _GlassTabButton(
                            isDarkMode: isDark,
                            isActive: isActive,
                            onTap: () => telemetry.switchTabByIndex(index),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            child: Text(
                              TelemetryEngine.tabLabels[index],
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.2,
                                color: isActive ? primary : onSurface,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

              // Right: Backend Mode (Ctrl+B), Theme Toggle, Copy Email CTA
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _GlassTabButton(
                    isDarkMode: isDark,
                    isActive: telemetry.backendMode,
                    onTap: telemetry.toggleBackendMode,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.memory, size: 16, color: primary),
                        if (screenW >= 640) ...[
                          const SizedBox(width: 8),
                          Text(
                            telemetry.backendMode
                                ? 'Exit X-Ray'
                                : 'Backend Mode',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: onSurface,
                            ),
                          ),
                        ],
                        if (screenW >= 820) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: (isDark
                                      ? const Color(0xFF2F3632)
                                      : const Color(0xFFDDE4DD))
                                  .withAlpha(180),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Ctrl+B',
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11,
                                color: onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  _GlassTabButton(
                    isDarkMode: isDark,
                    isActive: false,
                    onTap: widget.onToggleTheme,
                    width: 36,
                    height: 36,
                    padding: EdgeInsets.zero,
                    child: Icon(
                      isDark ? Icons.light_mode : Icons.dark_mode,
                      size: 16,
                      color: onSurface,
                    ),
                  ),
                  if (screenW >= 640) ...[
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: () => _copyEmail(isTopButton: true),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.content_copy,
                              size: 15,
                              color: onPrimary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _topEmailCopied ? 'Copied!' : 'Copy Email',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.2,
                                color: onPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveTabPanel(bool isDark, TelemetryEngine telemetry) {
    switch (telemetry.activeTabKey) {
      case 'projects':
        return _buildProjectsPanel(isDark, telemetry);
      case 'lab':
        return _buildLabPanel(isDark, telemetry);
      case 'experience':
        return _buildExperiencePanel(isDark);
      case 'contact':
        return _buildContactPanel(isDark);
      case 'overview':
      default:
        return _buildOverviewHeroPanel(isDark, telemetry);
    }
  }

  // TAB 1: OVERVIEW (Full-Screen Frosted Glass Hero Card)
  Widget _buildOverviewHeroPanel(bool isDark, TelemetryEngine telemetry) {
    final primary = isDark ? const Color(0xFF4EDEA3) : const Color(0xFF006C49);
    final onSurface =
        isDark ? const Color(0xFFDDE4DD) : const Color(0xFF161D19);
    final onSurfaceVariant =
        isDark ? const Color(0xFFBBCABF) : const Color(0xFF3C4A42);
    final screenH = MediaQuery.of(context).size.height;
    final screenW = MediaQuery.of(context).size.width;
    final isDesktop = screenW >= 1024;

    final heroMinHeight = (screenH - 112).clamp(620.0, 960.0);
    final heroTitleSize = (screenW * 0.068).clamp(48.0, 84.0);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1140),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // .hero-glow-backdrop::before ambient green halo
            Positioned.fill(
              child: CustomPaint(
                painter: _HeroBackdropGlowPainter(isDarkMode: isDark),
              ),
            ),

            // .glass-hero Rounded 24px Frosted Container
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 44, sigmaY: 44),
                child: Container(
                  width: double.infinity,
                  constraints: BoxConstraints(minHeight: heroMinHeight),
                  padding: EdgeInsets.all(isDesktop ? 48 : 32),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: isDark
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            stops: const [0.0, 0.45, 1.0],
                            colors: [
                              Colors.white.withAlpha(32),
                              Colors.white.withAlpha(8),
                              const Color(0xFF4EDEA3).withAlpha(20),
                            ],
                          )
                        : LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withAlpha(155),
                              Colors.white.withAlpha(80),
                            ],
                          ),
                    border: Border.all(
                      width: 1.4,
                      color: isDark
                          ? Colors.white.withAlpha(85)
                          : Colors.white.withAlpha(230),
                    ),
                  ),
                  child: Column(
                    // Shifts content to upper side instead of vertical center
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isDesktop)
                        Row(
                          // Aligns text block to upper-left while keeping balanced breathing room
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 6,
                              child: Padding(
                                // Adjust top/left values here if you want more/less corner spacing
                                padding: const EdgeInsets.only(top: 30, left: 12),
                                child: _buildHeroIdentityBlock(
                                  primary: primary,
                                  onSurface: onSurface,
                                  onSurfaceVariant: onSurfaceVariant,
                                  heroTitleSize: heroTitleSize,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 6,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 24, right: 32),
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: _buildRobotMascot(
                                    // 👇 ROBOT SIZE (Desktop): 490 on wide screens, 430 on laptops
                                    height: screenW >= 1280 ? 490 : 430,
                                    primary: primary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.only(top: 8, left: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHeroIdentityBlock(
                                primary: primary,
                                onSurface: onSurface,
                                onSurfaceVariant: onSurfaceVariant,
                                heroTitleSize: heroTitleSize,
                              ),
                              const SizedBox(height: 24),
                              Center(
                                child: _buildRobotMascot(
                                  // 👇 ROBOT SIZE (Tablet / Mobile): 420 on tablet, 360 on phone
                                  height: screenW >= 640 ? 420 : 360,
                                  primary: primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroIdentityBlock({
    required Color primary,
    required Color onSurface,
    required Color onSurfaceVariant,
    required double heroTitleSize,
  }) {
    // Crisp White in Dark Mode, Dark Ink in Light Mode
    final roleWhiteColor = widget.isDarkMode ? Colors.white : onSurface;
    final onPrimary =
        widget.isDarkMode ? const Color(0xFF003824) : Colors.white;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          PortfolioData.greetingLine,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
            height: 1.3,
            color: onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          PortfolioData.developerName.toUpperCase(),
          style: GoogleFonts.spaceGrotesk(
            fontSize: heroTitleSize,
            fontWeight: FontWeight.w700,
            height: 0.95,
            letterSpacing: -0.04 * heroTitleSize,
            color: primary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          PortfolioData.roleSubtitle,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 21,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
            color: roleWhiteColor,
          ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Text(
            PortfolioData.bio,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 14.5,
              fontWeight: FontWeight.w400,
              height: 1.55,
              color: onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 26),

        // Two Wide Action Buttons ("Let's Connect" & "Download My Resume")
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final connectBtn = InkWell(
                onTap: () {
                  TelemetryEngine.instance.switchTabByKey('contact');
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.handshake_outlined,
                        size: 18,
                        color: onPrimary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Let's Connect",
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.1,
                          color: onPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );

              final resumeBtn = InkWell(
                onTap: () {
                  TelemetryEngine.instance.logEvent(
                    'RESUME: download_resume clicked',
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text(
                        'Resume download started (Pranjal_Resume.pdf)',
                      ),
                      backgroundColor: widget.isDarkMode
                          ? const Color(0xFF1A211D)
                          : const Color(0xFF006C49),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: widget.isDarkMode
                        ? Colors.white.withAlpha(18)
                        : Colors.white.withAlpha(190),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      width: 1.25,
                      color: primary.withAlpha(165),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.download_rounded,
                        size: 18,
                        color: primary,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Download My Resume',
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.1,
                            color: primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );

              if (constraints.maxWidth >= 400) {
                return Row(
                  children: [
                    Expanded(child: connectBtn),
                    const SizedBox(width: 14),
                    Expanded(child: resumeBtn),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  connectBtn,
                  const SizedBox(height: 12),
                  resumeBtn,
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRobotMascot({required double height, required Color primary}) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        // .robot-mascot-wrap::before dark radial shadow backdrop
        Container(
          width: height * 0.85,
          height: height * 0.85,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(0xFF030805).withAlpha(55),
                const Color(0xFF040B07).withAlpha(20),
                Colors.transparent,
              ],
              stops: const [0.0, 0.44, 0.72],
            ),
          ),
        ),
        Image.asset(
          PortfolioData.robotMascotAsset,
          height: height,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Container(
            width: 240,
            height: height * 0.78,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF09100C).withAlpha(190),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: primary.withAlpha(110)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.smart_toy_outlined, size: 64, color: primary),
                const SizedBox(height: 12),
                Text(
                  'Place robot image at:\n${PortfolioData.robotMascotAsset}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomContactInfo({
    required Color onSurface,
    required Color onSurfaceVariant,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: 'E ',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              color: onSurfaceVariant,
            ),
            children: [
              TextSpan(
                text: PortfolioData.email,
                style: TextStyle(color: onSurface),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text.rich(
          TextSpan(
            text: 'S ',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              color: onSurfaceVariant,
            ),
            children: [
              TextSpan(
                text: PortfolioData.stackLine,
                style: TextStyle(color: onSurface),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBioAndLinks({
    required Color primary,
    required Color onSurface,
    required TelemetryEngine telemetry,
    required bool alignRight,
  }) {
    return Column(
      crossAxisAlignment:
          alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            _quickJumpLink('/ Projects', primary, () {
              telemetry.switchTabByKey('projects');
            }),
            _quickJumpLink('/ Lab', onSurface, () {
              telemetry.switchTabByKey('lab');
            }),
            _quickJumpLink('/ Stack', onSurface, () {
              telemetry.switchTabByKey('experience');
            }),
            _quickJumpLink('/ Contact', onSurface, () {
              telemetry.switchTabByKey('contact');
            }),
          ],
        ),
      ],
    );
  } 

  Widget _quickJumpLink(String text, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 11,
          color: color,
        ),
      ),
    );
  }

  // TAB 2: PROJECTS & CASE STUDIES
  Widget _buildProjectsPanel(bool isDark, TelemetryEngine telemetry) {
    final primary = isDark ? const Color(0xFF4EDEA3) : const Color(0xFF006C49);
    final onPrimary = isDark ? const Color(0xFF003824) : Colors.white;
    final onSurface =
        isDark ? const Color(0xFFDDE4DD) : const Color(0xFF161D19);
    final onSurfaceVariant =
        isDark ? const Color(0xFFBBCABF) : const Color(0xFF3C4A42);

    final filteredProjects = PortfolioData.projects.where((p) {
      if (telemetry.projectFilter == 'all') return true;
      return p.category == telemetry.projectFilter;
    }).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1152),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Projects & Case Studies',
                      style: TextStyle(
                        fontSize:
                            MediaQuery.of(context).size.width >= 1024 ? 32 : 24,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.5,
                        color: onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Filter by platform in memory—zero network round-trips.',
                      style: TextStyle(fontSize: 14, color: onSurfaceVariant),
                    ),
                  ],
                ),

                // Filter Tabs
                _GlassSurface(
                  isDarkMode: isDark,
                  borderRadius: 12,
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _filterButton(
                        label: 'All (3)',
                        filterKey: 'all',
                        isDark: isDark,
                        primary: primary,
                        onSurfaceVariant: onSurfaceVariant,
                        telemetry: telemetry,
                      ),
                      const SizedBox(width: 4),
                      _filterButton(
                        label: 'Mobile Apps (2)',
                        filterKey: 'mobile',
                        isDark: isDark,
                        primary: primary,
                        onSurfaceVariant: onSurfaceVariant,
                        telemetry: telemetry,
                      ),
                      const SizedBox(width: 4),
                      _filterButton(
                        label: 'Web Platforms (1)',
                        filterKey: 'web',
                        isDark: isDark,
                        primary: primary,
                        onSurfaceVariant: onSurfaceVariant,
                        telemetry: telemetry,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 3-Column Responsive Grid
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 960
                    ? 3
                    : constraints.maxWidth >= 640
                        ? 2
                        : 1;
                final cardWidth =
                    (constraints.maxWidth - (cols - 1) * 20) / cols;

                return Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  children: filteredProjects.map((project) {
                    return SizedBox(
                      width: cardWidth,
                      child: _GlassSurface(
                        isDarkMode: isDark,
                        borderRadius: 12,
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  project.indexLabel,
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                    color: primary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  project.title,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: onSurface,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  project.tagline,
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: 1.5,
                                    color: onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.only(top: 12),
                              decoration: BoxDecoration(
                                border: Border(
                                  top: BorderSide(
                                    color: Colors.white.withAlpha(26),
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    project.latencyBadge,
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 11,
                                      color: onSurfaceVariant,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => _openProjectDrawer(project),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: primary,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'Inspect',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: onPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterButton({
    required String label,
    required String filterKey,
    required bool isDark,
    required Color primary,
    required Color onSurfaceVariant,
    required TelemetryEngine telemetry,
  }) {
    final active = telemetry.projectFilter == filterKey;
    return InkWell(
      onTap: () => telemetry.setProjectFilter(filterKey),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? (isDark ? const Color(0xFF242C27) : Colors.white)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: active ? primary : onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  // TAB 3: ENGINEERING LAB
  Widget _buildLabPanel(bool isDark, TelemetryEngine telemetry) {
    final primary = isDark ? const Color(0xFF4EDEA3) : const Color(0xFF006C49);
    final onPrimary = isDark ? const Color(0xFF003824) : Colors.white;
    final surfaceLow =
        isDark ? const Color(0xFF161D19) : const Color(0xFFEEF6EE);
    final surfaceContainer =
        isDark ? const Color(0xFF1A211D) : const Color(0xFFE8F0E9);
    final surfaceHighest =
        isDark ? const Color(0xFF2F3632) : const Color(0xFFDDE4DD);
    final secondaryContainer =
        isDark ? const Color(0xFF21523C) : const Color(0xFFB7EBCE);
    final onSecondaryContainer =
        isDark ? const Color(0xFF91C4A8) : const Color(0xFF3C6C54);
    final onSurface =
        isDark ? const Color(0xFFDDE4DD) : const Color(0xFF161D19);
    final onSurfaceVariant =
        isDark ? const Color(0xFFBBCABF) : const Color(0xFF3C4A42);
    final outlineVariant =
        isDark ? const Color(0xFF3C4A42) : const Color(0xFFBBCABF);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1152),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Engineering Lab',
              style: TextStyle(
                fontSize: MediaQuery.of(context).size.width >= 1024 ? 32 : 24,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.5,
                color: onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Interactive zero-dependency demos. Every click updates the Ctrl + B telemetry stream.',
              style: TextStyle(fontSize: 14, color: onSurfaceVariant),
            ),
            const SizedBox(height: 24),

            LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= 900;
                final card1 = Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: surfaceLow,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Live Study Room Seat Map',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: onSurface,
                            ),
                          ),
                          Text(
                            '${telemetry.seatsOccupied} / 6 Occupied',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Click any desk to toggle live occupancy state.',
                        style: TextStyle(fontSize: 14, color: onSurfaceVariant),
                      ),
                      const SizedBox(height: 18),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 2.7,
                        ),
                        itemCount: telemetry.seats.length,
                        itemBuilder: (_, idx) {
                          final seat = telemetry.seats[idx];
                          return InkWell(
                            onTap: () => telemetry.toggleSeat(idx),
                            borderRadius: BorderRadius.circular(4),
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: seat.isOccupied
                                    ? secondaryContainer
                                    : surfaceContainer,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: outlineVariant),
                              ),
                              child: Text(
                                '${seat.id} · ${seat.isOccupied ? "Busy" : "Free"}',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  color: seat.isOccupied
                                      ? onSecondaryContainer
                                      : onSurface,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );

                final card2 = Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: surfaceLow,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'API Cache vs. Cold DB Benchmark',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: onSurface,
                            ),
                          ),
                          Text(
                            telemetry.latencyReadout,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Compare PostgreSQL cold query vs. Redis edge cache response.',
                        style: TextStyle(fontSize: 14, color: onSurfaceVariant),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: surfaceContainer,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: outlineVariant),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'GET /api/v1/members/checkin',
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                    color: onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  telemetry.latencyMs,
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                    color: primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                width: double.infinity,
                                height: 8,
                                color: surfaceHighest,
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: telemetry.latencyBarFraction,
                                  child: Container(
                                    height: 8,
                                    color: primary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          InkWell(
                            onTap: telemetry.runColdDbQuery,
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: surfaceContainer,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: outlineVariant),
                              ),
                              child: Text(
                                'Run Cold DB Query',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: onSurface,
                                ),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: telemetry.runRedisCacheHit,
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Run Redis Cache Hit',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );

                if (isDesktop) {
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: card1),
                        const SizedBox(width: 24),
                        Expanded(child: card2),
                      ],
                    ),
                  );
                }
                return Column(
                  children: [
                    card1,
                    const SizedBox(height: 20),
                    card2,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // TAB 4: EXPERIENCE & ENGINEERING STACK
  Widget _buildExperiencePanel(bool isDark) {
    final primary = isDark ? const Color(0xFF4EDEA3) : const Color(0xFF006C49);
    final surfaceLow =
        isDark ? const Color(0xFF161D19) : const Color(0xFFEEF6EE);
    final onSurface =
        isDark ? const Color(0xFFDDE4DD) : const Color(0xFF161D19);
    final onSurfaceVariant =
        isDark ? const Color(0xFFBBCABF) : const Color(0xFF3C4A42);
    final outlineVariant =
        isDark ? const Color(0xFF3C4A42) : const Color(0xFFBBCABF);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1152),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Experience & Engineering Stack',
              style: TextStyle(
                fontSize: MediaQuery.of(context).size.width >= 1024 ? 32 : 24,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.5,
                color: onSurface,
              ),
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= 900;
                final timelineCard = Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: surfaceLow,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Timeline',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: onSurface,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...List.generate(PortfolioData.timeline.length, (i) {
                        final item = PortfolioData.timeline[i];
                        final isFirst = i == 0;
                        return Container(
                          padding: EdgeInsets.only(bottom: isFirst ? 16 : 0),
                          margin: EdgeInsets.only(bottom: isFirst ? 16 : 0),
                          decoration: isFirst
                              ? BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(color: outlineVariant),
                                  ),
                                )
                              : null,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['period']!,
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  color: primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item['role']!,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item['detail']!,
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.5,
                                  color: onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                );

                final toolsCard = Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: surfaceLow,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tools I Ship With',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: onSurface,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MOBILE & UI',
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                    color: primary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  PortfolioData.mobileUiTools,
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: 1.5,
                                    color: onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'BACKEND & DATA',
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                    color: primary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  PortfolioData.backendDataTools,
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: 1.5,
                                    color: onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );

                if (isDesktop) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: timelineCard),
                      const SizedBox(width: 24),
                      Expanded(child: toolsCard),
                    ],
                  );
                }
                return Column(
                  children: [
                    timelineCard,
                    const SizedBox(height: 20),
                    toolsCard,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // TAB 5: QUICK CONNECT
  Widget _buildContactPanel(bool isDark) {
    final primary = isDark ? const Color(0xFF4EDEA3) : const Color(0xFF006C49);
    final onPrimary = isDark ? const Color(0xFF003824) : Colors.white;
    final surfaceLow =
        isDark ? const Color(0xFF161D19) : const Color(0xFFEEF6EE);
    final surfaceContainer =
        isDark ? const Color(0xFF1A211D) : const Color(0xFFE8F0E9);
    final onSurface =
        isDark ? const Color(0xFFDDE4DD) : const Color(0xFF161D19);
    final onSurfaceVariant =
        isDark ? const Color(0xFFBBCABF) : const Color(0xFF3C4A42);
    final outlineVariant =
        isDark ? const Color(0xFF3C4A42) : const Color(0xFFBBCABF);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1152),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Connect',
              style: TextStyle(
                fontSize: MediaQuery.of(context).size.width >= 1024 ? 32 : 24,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.5,
                color: onSurface,
              ),
            ),
            const SizedBox(height: 24),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 576),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: surfaceLow,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Available for internships, freelance app/web builds, and hackathon collaborations.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        InkWell(
                          onTap: () => _copyEmail(isTopButton: false),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: primary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.content_copy,
                                  size: 16,
                                  color: onPrimary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _cardEmailCopied
                                      ? 'Copied!'
                                      : PortfolioData.email,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: onPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        _externalLinkChip(
                          label: 'GitHub',
                          url: PortfolioData.githubUrl,
                          bg: surfaceContainer,
                          border: outlineVariant,
                          textCol: onSurface,
                        ),
                        _externalLinkChip(
                          label: 'LinkedIn',
                          url: PortfolioData.linkedinUrl,
                          bg: surfaceContainer,
                          border: outlineVariant,
                          textCol: onSurface,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _externalLinkChip({
    required String label,
    required String url,
    required Color bg,
    required Color border,
    required Color textCol,
  }) {
    return InkWell(
      onTap: () {
        Clipboard.setData(ClipboardData(text: url));
        TelemetryEngine.instance.logEvent('CLIPBOARD: copied $url');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$label URL copied: $url'),
            duration: const Duration(seconds: 2),
          ),
        );
      },
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: textCol,
          ),
        ),
      ),
    );
  }
}

// Reusable Crystal Glass Tab Button (.glass-tab / .glass-tab-active)
class _GlassTabButton extends StatelessWidget {
  final bool isDarkMode;
  final bool isActive;
  final VoidCallback onTap;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double? width;
  final double? height;

  const _GlassTabButton({
    required this.isDarkMode,
    required this.isActive,
    required this.onTap,
    required this.child,
    required this.padding,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            width: width,
            height: height,
            padding: padding,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: isActive
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDarkMode
                          ? [
                              const Color(0xFF4EDEA3).withAlpha(64),
                              const Color(0xFF10B981).withAlpha(23),
                            ]
                          : [
                              const Color(0xFF10B981).withAlpha(56),
                              const Color(0xFF10B981).withAlpha(20),
                            ],
                    )
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDarkMode
                          ? [
                              Colors.white.withAlpha(28),
                              Colors.white.withAlpha(8),
                            ]
                          : [
                              Colors.white.withAlpha(184),
                              Colors.white.withAlpha(107),
                            ],
                    ),
              border: Border.all(
                color: isActive
                    ? (isDarkMode
                        ? const Color(0xFF4EDEA3).withAlpha(115)
                        : const Color(0xFF006C49).withAlpha(97))
                    : (isDarkMode
                        ? Colors.white.withAlpha(36)
                        : const Color(0xFF006C49).withAlpha(36)),
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

// Reusable Frosted Glass Container for Project Cards & Filter Bar
class _GlassSurface extends StatelessWidget {
  final bool isDarkMode;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final Widget child;

  const _GlassSurface({
    required this.isDarkMode,
    required this.borderRadius,
    required this.padding,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDarkMode
                  ? [
                      Colors.white.withAlpha(28),
                      Colors.white.withAlpha(8),
                    ]
                  : [
                      Colors.white.withAlpha(184),
                      Colors.white.withAlpha(107),
                    ],
            ),
            border: Border.all(
              color: isDarkMode
                  ? Colors.white.withAlpha(36)
                  : const Color(0xFF006C49).withAlpha(36),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

// CustomPainter replicating .tech-stage radial spotlights + 40px grid
class _TechStagePainter extends CustomPainter {
  final bool isDarkMode;

  _TechStagePainter({required this.isDarkMode});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    if (isDarkMode) {
      final glows = [
        (
          Alignment(-0.84, -0.44),
          0.36,
          const Color(0xFF10B981).withAlpha(71),
        ),
        (
          Alignment(-0.72, 0.44),
          0.34,
          const Color(0xFF4EDEA3).withAlpha(46),
        ),
        (
          Alignment(0.16, -1.05),
          0.68,
          const Color(0xFF10B981).withAlpha(51),
        ),
        (
          Alignment(0.76, -0.50),
          0.45,
          const Color(0xFF4EDEA3).withAlpha(26),
        ),
      ];

      for (final g in glows) {
        final paint = Paint()
          ..shader = RadialGradient(
            center: g.$1,
            radius: g.$2,
            colors: [g.$3, Colors.transparent],
          ).createShader(rect);
        canvas.drawRect(rect, paint);
      }
    } else {
      final glows = [
        (
          Alignment(-0.84, -0.44),
          0.36,
          const Color(0xFF006C49).withAlpha(41),
        ),
        (
          Alignment(0.16, -1.05),
          0.68,
          const Color(0xFF006C49).withAlpha(31),
        ),
      ];
      for (final g in glows) {
        final paint = Paint()
          ..shader = RadialGradient(
            center: g.$1,
            radius: g.$2,
            colors: [g.$3, Colors.transparent],
          ).createShader(rect);
        canvas.drawRect(rect, paint);
      }
    }

    // 40px x 40px Grid Overlay
    final gridPaint = Paint()
      ..color = isDarkMode
          ? const Color(0xFF4EDEA3).withAlpha(10)
          : const Color(0xFF006C49).withAlpha(12)
      ..strokeWidth = 1.0;

    const step = 40.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TechStagePainter oldDelegate) =>
      oldDelegate.isDarkMode != isDarkMode;
}

// CustomPainter replicating .hero-glow-backdrop::before
class _HeroBackdropGlowPainter extends CustomPainter {
  final bool isDarkMode;

  _HeroBackdropGlowPainter({required this.isDarkMode});

  @override
  void paint(Canvas canvas, Size size) {
    if (!isDarkMode) return;
    final rect = Rect.fromLTWH(-24, -24, size.width + 48, size.height + 48);
    final paint1 = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.68, 0.04),
        radius: 0.58,
        colors: [
          const Color(0xFF6EAF73).withAlpha(76),
          const Color(0xFF10B981).withAlpha(36),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 0.74],
      ).createShader(rect);
    canvas.drawRect(rect, paint1);
  }

  @override
  bool shouldRepaint(covariant _HeroBackdropGlowPainter oldDelegate) =>
      oldDelegate.isDarkMode != isDarkMode;
}