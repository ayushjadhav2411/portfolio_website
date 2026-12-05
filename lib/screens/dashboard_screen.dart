import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/telemetry_engine.dart';
import '../data/portfolio_data.dart';
import '../widgets/command_palette.dart';
import '../widgets/project_drawer.dart';
import '../widgets/xray_machine_view.dart';

class DashboardScreen extends StatefulWidget {
  final bool isDarkMode;
  final Color accentColor;
  final List<Color> availableAccents;
  final VoidCallback onToggleTheme;
  final ValueChanged<Color> onChangeAccent;

  const DashboardScreen({
    super.key,
    required this.isDarkMode,
    required this.accentColor,
    required this.availableAccents,
    required this.onToggleTheme,
    required this.onChangeAccent,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final Map<String, bool> _cardArchToggle = {};
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  bool _sendingMsg = false;

  void _openCommandPalette() {
    showDialog(
      context: context,
      builder: (_) => CommandPaletteDialog(
        accentColor: widget.accentColor,
        onToggleTheme: widget.onToggleTheme,
        onOpenProject: _openProjectDrawer,
      ),
    );
  }

  void _openProjectDrawer(ProjectItem project) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Project Details',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => ProjectDetailDrawer(project: project),
      transitionBuilder: (_, anim, __, child) {
        final offset = Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(
          CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
        );
        return SlideTransition(position: offset, child: child);
      },
    );
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    TelemetryEngine.instance.log(
      channel: LogChannel.systemAction,
      action: 'Clipboard.setData("$text")',
      detail: 'Copied $label in 0.1ms (zero redirect)',
      latency: '0.1ms',
      payloadSize: '${text.length} B',
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied: $text'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final telemetry = TelemetryEngine.instance;
    final isDark = widget.isDarkMode;
    final bgColor = isDark ? const Color(0xFF080C14) : const Color(0xFFF1F5F9);
    final cardColor = isDark ? const Color(0xFF0F172A) : Colors.white;
    final borderColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);

    return ListenableBuilder(
      listenable: telemetry,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: bgColor,
          body: Column(
            children: [
              // Persistent Top App Shell
              _buildTopAppBar(cardColor, borderColor, telemetry),

              // Main Content Area: Instant Switch between Designer UI and Ctrl+B Machine View
              Expanded(
                child: telemetry.isXrayMode
                    ? XrayMachineView(
                        accentColor: widget.accentColor,
                        isDarkMode: widget.isDarkMode,
                      )
                    : Column(
                        children: [
                          if (telemetry.isQuickScanMode)
                            _buildJudgeQuickScanBanner(cardColor, borderColor),
                          Expanded(
                            child: IndexedStack(
                              index: telemetry.activeTabIndex,
                              children: [
                                _buildOverviewTab(cardColor, borderColor, telemetry),
                                _buildProjectsTab(cardColor, borderColor),
                                _buildArchitectureTab(cardColor, borderColor),
                                _buildContactTab(cardColor, borderColor, telemetry),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopAppBar(Color cardColor, Color borderColor, TelemetryEngine telemetry) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Wrap(
            spacing: 14,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Brand Identity + Navigation Tabs
              Wrap(
                spacing: 16,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: widget.accentColor,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Text(
                          'ST',
                          style: TextStyle(fontWeight: FontWeight.w900, color: Colors.black, fontSize: 14),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            PortfolioData.developerName,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          Text(
                            PortfolioData.roleTitle,
                            style: TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (!telemetry.isXrayMode)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: widget.isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(TelemetryEngine.tabNames.length, (index) {
                          final active = telemetry.activeTabIndex == index;
                          return InkWell(
                            onTap: () => telemetry.setTab(index),
                            borderRadius: BorderRadius.circular(7),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: active ? widget.accentColor : Colors.transparent,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                TelemetryEngine.tabNames[index],
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: active ? FontWeight.bold : FontWeight.w500,
                                  color: active ? Colors.black : null,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                ],
              ),

              // Action Controls: Ctrl+B X-Ray, Judge Quick-Scan, Ctrl+K, Theme
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  // Signature Ctrl + B Backend X-Ray Button
                  InkWell(
                    onTap: () => telemetry.toggleXrayMode(trigger: 'Top Bar Button'),
                    borderRadius: BorderRadius.circular(9),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: telemetry.isXrayMode
                            ? widget.accentColor
                            : widget.accentColor.withAlpha(26),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: widget.accentColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.terminal_rounded,
                            size: 16,
                            color: telemetry.isXrayMode ? Colors.black : widget.accentColor,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            telemetry.isXrayMode ? 'Exit X-Ray (Ctrl+B)' : 'Backend X-Ray (Ctrl+B)',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: telemetry.isXrayMode ? Colors.black : widget.accentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Judge Quick-Scan Toggle
                  if (!telemetry.isXrayMode)
                    OutlinedButton.icon(
                      onPressed: telemetry.toggleQuickScanMode,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: telemetry.isQuickScanMode ? widget.accentColor : null,
                        side: BorderSide(
                          color: telemetry.isQuickScanMode ? widget.accentColor : borderColor,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
                      ),
                      icon: const Icon(Icons.bolt_rounded, size: 16),
                      label: Text(
                        telemetry.isQuickScanMode ? 'Quick-Scan: ON' : 'Judge Quick-Scan',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),

                  // Ctrl+K Command Palette Trigger
                  OutlinedButton.icon(
                    onPressed: _openCommandPalette,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: borderColor),
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
                    ),
                    icon: const Icon(Icons.search_rounded, size: 16),
                    label: const Text('Ctrl+K', style: TextStyle(fontFamily: 'monospace', fontSize: 12)),
                  ),

                  // Dark / Light Theme Switch
                  IconButton(
                    tooltip: 'Toggle Dark / Light Mode',
                    onPressed: widget.onToggleTheme,
                    icon: Icon(widget.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded, size: 20),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJudgeQuickScanBanner(Color cardColor, Color borderColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: widget.accentColor.withAlpha(22),
        border: Border(bottom: BorderSide(color: widget.accentColor.withAlpha(110))),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Wrap(
            spacing: 16,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified_rounded, color: widget.accentColor, size: 20),
                  const SizedBox(width: 10),
                  const Text(
                    '30-SEC JUDGE BRIEF: 3 Shipped Apps (Gym SaaS, Poojari & Samagri Commerce, Study Room Seat Telemetry) • Built 100% in Flutter',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () => _copyToClipboard(PortfolioData.email, 'Developer Email'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.accentColor,
                  foregroundColor: Colors.black,
                ),
                icon: const Icon(Icons.copy_rounded, size: 15),
                label: const Text('1-Click Copy Email', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewTab(Color cardColor, Color borderColor, TelemetryEngine telemetry) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bento Row: Hero Card + Live Telemetry & Sandbox Card
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 900;
                  final heroCard = _buildHeroBentoCard(cardColor, borderColor, telemetry);
                  final sandboxCard = _buildSandboxBentoCard(cardColor, borderColor, telemetry);

                  if (isWide) {
                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(flex: 3, child: heroCard),
                          const SizedBox(width: 18),
                          Expanded(flex: 2, child: sandboxCard),
                        ],
                      ),
                    );
                  }
                  return Column(
                    children: [
                      heroCard,
                      const SizedBox(height: 18),
                      sandboxCard,
                    ],
                  );
                },
              ),

              const SizedBox(height: 22),

              // Featured Projects Section Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Featured Production Builds',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  TextButton.icon(
                    onPressed: () => telemetry.setTab(1),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: const Text('Open Full Case Studies'),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 3 Flagship Projects Bento Grid
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth > 960
                      ? 3
                      : constraints.maxWidth > 620
                          ? 2
                          : 1;
                  final itemWidth = (constraints.maxWidth - (cols - 1) * 18) / cols;
                  return Wrap(
                    spacing: 18,
                    runSpacing: 18,
                    children: PortfolioData.projects
                        .map(
                          (proj) => SizedBox(
                            width: itemWidth,
                            child: _buildProjectBentoCard(proj, cardColor, borderColor),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroBentoCard(Color cardColor, Color borderColor, TelemetryEngine telemetry) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Live Availability Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF00E5A0).withAlpha(25),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF00E5A0).withAlpha(110)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 9, color: Color(0xFF00E5A0)),
                    SizedBox(width: 7),
                    Text(
                      PortfolioData.statusBadge,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF00E5A0)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Hi, I\'m ${PortfolioData.developerName}.',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: -0.5),
              ),
              const SizedBox(height: 4),
              Text(
                '${PortfolioData.roleTitle} — Building Fast, Transparent Software',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: widget.accentColor),
              ),
              const SizedBox(height: 12),
              const Text(
                PortfolioData.bio,
                style: TextStyle(fontSize: 14.5, height: 1.55, color: Color(0xFF94A3B8)),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Key Metrics Strip
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: PortfolioData.highlightStats
                    .map(
                      (s) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: widget.isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s['value']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            Text(s['label']!, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 18),
              // Low-Load Instant Action Buttons
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => telemetry.setTab(1),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.accentColor,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    ),
                    icon: const Icon(Icons.rocket_launch_rounded, size: 18),
                    label: const Text('Explore 3 Projects', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _copyToClipboard(PortfolioData.email, 'Email'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 17),
                    label: const Text('Copy Email'),
                  ),
                  OutlinedButton.icon(
                    onPressed: telemetry.toggleRespect,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: telemetry.hasUpvoted ? widget.accentColor : null,
                      side: BorderSide(color: telemetry.hasUpvoted ? widget.accentColor : borderColor),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    ),
                    icon: Icon(
                      telemetry.hasUpvoted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      size: 17,
                      color: telemetry.hasUpvoted ? widget.accentColor : null,
                    ),
                    label: Text('Upvote (${telemetry.respectCount})'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSandboxBentoCard(Color cardColor, Color borderColor, TelemetryEngine telemetry) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'LIVE SYSTEM & THEME SANDBOX',
                    style: TextStyle(fontFamily: 'monospace', fontSize: 11.5, fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: widget.accentColor.withAlpha(30),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${telemetry.totalOperations} OPS LOGGED',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: widget.accentColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Real-Time Accent Engine',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                'Restyle the entire compiled Flutter app in 0ms:',
                style: TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                children: widget.availableAccents.map((c) {
                  final selected = c.toARGB32() == widget.accentColor.toARGB32();
                  return InkWell(
                    onTap: () => widget.onChangeAccent(c),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected ? Colors.white : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: selected ? const Icon(Icons.check, size: 16, color: Colors.black) : null,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF06090F),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: widget.accentColor.withAlpha(90)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HONEST BACKEND INSPECTOR',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: widget.accentColor,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Want to see the live execution logs, memory cache & data pipeline running behind this UI?',
                  style: TextStyle(fontSize: 12, color: Color(0xFFCBD5E1), height: 1.4),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => telemetry.toggleXrayMode(trigger: 'Sandbox Card'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.accentColor,
                      foregroundColor: Colors.black,
                    ),
                    icon: const Icon(Icons.memory_rounded, size: 17),
                    label: const Text(
                      'Launch Backend X-Ray (Ctrl+B)',
                      style: TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectBentoCard(ProjectItem proj, Color cardColor, Color borderColor) {
    final showArch = _cardArchToggle[proj.id] ?? false;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: proj.accentColor.withAlpha(28),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(proj.icon, color: proj.accentColor, size: 22),
              ),
              const Spacer(),
              // Inline [UI | Arch] Toggle Switcher
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: widget.isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _miniTab('UI', !showArch, proj.accentColor, () {
                      setState(() => _cardArchToggle[proj.id] = false);
                    }),
                    _miniTab('Arch', showArch, proj.accentColor, () {
                      setState(() => _cardArchToggle[proj.id] = true);
                    }),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            proj.title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            proj.category,
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: proj.accentColor),
          ),
          const SizedBox(height: 10),
          if (!showArch) ...[
            Text(
              proj.tagline,
              style: const TextStyle(fontSize: 13.5, height: 1.45, color: Color(0xFF94A3B8)),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: proj.accentColor.withAlpha(20),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                proj.impactMetric,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ] else ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF06090F),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: proj.architectureNodes
                    .map(
                      (node) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          '→ $node',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            color: proj.accentColor,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: proj.techStack
                .take(3)
                .map(
                  (t) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: widget.isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(t, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _openProjectDrawer(proj),
              icon: const Icon(Icons.open_in_new_rounded, size: 16),
              label: const Text('Inspect Case Study & Demo'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniTab(String label, bool active, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: active ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: active ? Colors.black : null,
          ),
        ),
      ),
    );
  }

  Widget _buildProjectsTab(Color cardColor, Color borderColor) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Shipped Applications & Platforms', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text(
                'Switch any card between UI View and System Architecture, or open the interactive slide-over drawer.',
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
              const SizedBox(height: 20),
              ...PortfolioData.projects.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: _buildProjectBentoCard(p, cardColor, borderColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildArchitectureTab(Color cardColor, Color borderColor) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tech Stack & Zero-Lag Engineering', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text(
                'Designed for instant interaction (<16ms frame times), offline resilience, and transparent state flow.',
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth > 860 ? 2 : 1;
                  final w = (constraints.maxWidth - (cols - 1) * 18) / cols;
                  return Wrap(
                    spacing: 18,
                    runSpacing: 18,
                    children: PortfolioData.skillGroups
                        .map(
                          (g) => SizedBox(
                            width: w,
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: borderColor),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(g.icon, color: widget.accentColor),
                                      const SizedBox(width: 10),
                                      Text(g.domain, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: g.skills
                                        .map(
                                          (s) => Chip(
                                            label: Text(s, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactTab(Color cardColor, Color borderColor, TelemetryEngine telemetry) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Direct Connect', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text(
                  'Send a message directly—every submission is also traced live inside the Ctrl+B Backend X-Ray terminal.',
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13.5),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _copyToClipboard(PortfolioData.email, 'Email'),
                      icon: const Icon(Icons.email_rounded, size: 17),
                      label: const Text(PortfolioData.email),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _copyToClipboard(PortfolioData.github, 'GitHub'),
                      icon: const Icon(Icons.code_rounded, size: 17),
                      label: const Text(PortfolioData.github),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Your Name / Organization',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Your Email',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _msgCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Project Idea, Internship Role, or Judge Feedback',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _sendingMsg
                        ? null
                        : () async {
                            if (_nameCtrl.text.trim().isEmpty || _msgCtrl.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please enter your name and message')),
                              );
                              return;
                            }
                            setState(() => _sendingMsg = true);
                            await telemetry.submitContactMessage(
                              senderName: _nameCtrl.text.trim(),
                              senderEmail: _emailCtrl.text.trim().isEmpty ? 'visitor@demo.local' : _emailCtrl.text.trim(),
                              message: _msgCtrl.text.trim(),
                            );
                            if (!mounted) return;
                            setState(() {
                              _sendingMsg = false;
                              _nameCtrl.clear();
                              _emailCtrl.clear();
                              _msgCtrl.clear();
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Dispatched! Press Ctrl+B to inspect the cloud packet log.'),
                              ),
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.accentColor,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: Text(
                      _sendingMsg ? 'Dispatching Packet...' : 'Dispatch Message',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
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