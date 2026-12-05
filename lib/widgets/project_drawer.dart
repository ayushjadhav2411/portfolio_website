import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/telemetry_engine.dart';
import '../data/portfolio_data.dart';

class ProjectDetailDrawer extends StatefulWidget {
  final ProjectItem project;

  const ProjectDetailDrawer({super.key, required this.project});

  @override
  State<ProjectDetailDrawer> createState() => _ProjectDetailDrawerState();
}

class _ProjectDetailDrawerState extends State<ProjectDetailDrawer> {
  bool _showArchitecture = false;
  int _selectedStudySeat = 4;
  bool _samagriAdded = true;

  @override
  void initState() {
    super.initState();
    TelemetryEngine.instance.log(
      channel: LogChannel.localCache,
      action: 'ProjectDrawer.open("${widget.project.id}")',
      detail: 'Loaded full case study & architecture graph from Dart heap',
      latency: '0.2ms',
      payloadSize: '4.1 KB',
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF0F172A) : Colors.white;
    final cardBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);

    return Align(
      alignment: Alignment.centerRight,
      child: Material(
        color: surface,
        elevation: 24,
        child: SizedBox(
          width: MediaQuery.of(context).size.width > 680 ? 640 : MediaQuery.of(context).size.width * 0.94,
          height: double.infinity,
          child: Column(
            children: [
              // Drawer Top Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0)),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: p.accentColor.withAlpha(30),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(p.icon, color: p.accentColor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.title,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            p.category,
                            style: TextStyle(fontSize: 12, color: p.accentColor, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),

              // Body Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // [UI Preview | System Architecture] Switcher
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _modeButton(
                                label: 'Interactive UI Preview',
                                icon: Icons.phone_iphone_rounded,
                                selected: !_showArchitecture,
                                color: p.accentColor,
                                onTap: () {
                                  setState(() => _showArchitecture = false);
                                  TelemetryEngine.instance.log(
                                    channel: LogChannel.uiEvent,
                                    action: 'ProjectView.switch("UI_PREVIEW")',
                                    detail: 'Rendered interactive widget preview for ${p.title}',
                                    latency: '0.1ms',
                                    payloadSize: '0 KB',
                                  );
                                },
                              ),
                            ),
                            Expanded(
                              child: _modeButton(
                                label: 'System Architecture',
                                icon: Icons.account_tree_rounded,
                                selected: _showArchitecture,
                                color: p.accentColor,
                                onTap: () {
                                  setState(() => _showArchitecture = true);
                                  TelemetryEngine.instance.log(
                                    channel: LogChannel.uiEvent,
                                    action: 'ProjectView.switch("ARCHITECTURE")',
                                    detail: 'Rendered backend data-flow pipeline for ${p.title}',
                                    latency: '0.1ms',
                                    payloadSize: '0 KB',
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Dynamic Preview Box
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: _showArchitecture
                            ? _buildArchitectureDiagram(p, cardBg)
                            : _buildInteractiveMockup(p, cardBg),
                      ),

                      const SizedBox(height: 20),

                      // Measurable Impact Banner
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: p.accentColor.withAlpha(24),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: p.accentColor.withAlpha(110)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.trending_up_rounded, color: p.accentColor),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Outcome: ${p.impactMetric}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                      const Text('THE PROBLEM', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
                      const SizedBox(height: 6),
                      Text(p.problem, style: const TextStyle(height: 1.5, fontSize: 14)),

                      const SizedBox(height: 16),
                      const Text('ENGINEERING SOLUTION', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
                      const SizedBox(height: 6),
                      Text(p.solution, style: const TextStyle(height: 1.5, fontSize: 14)),

                      const SizedBox(height: 18),
                      const Text('CORE CAPABILITIES', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
                      const SizedBox(height: 8),
                      ...p.keyFeatures.map(
                        (f) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.check_circle_rounded, size: 17, color: p.accentColor),
                              const SizedBox(width: 8),
                              Expanded(child: Text(f, style: const TextStyle(fontSize: 13.5))),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),
                      const Text('TECH STACK', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: p.techStack
                            .map(
                              (t) => Chip(
                                label: Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                backgroundColor: cardBg,
                              ),
                            )
                            .toList(),
                      ),

                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: p.repoUrl));
                                TelemetryEngine.instance.log(
                                  channel: LogChannel.systemAction,
                                  action: 'Clipboard.copy("${p.repoUrl}")',
                                  detail: 'Copied repository URL',
                                  latency: '0.1ms',
                                  payloadSize: '48 B',
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Copied repo URL: ${p.repoUrl}')),
                                );
                              },
                              icon: const Icon(Icons.code_rounded, size: 18),
                              label: const Text('Copy Repo Link'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: p.liveDemoUrl));
                                TelemetryEngine.instance.log(
                                  channel: LogChannel.systemAction,
                                  action: 'Clipboard.copy("${p.liveDemoUrl}")',
                                  detail: 'Copied live deployment URL',
                                  latency: '0.1ms',
                                  payloadSize: '48 B',
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Copied live demo URL: ${p.liveDemoUrl}')),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: p.accentColor,
                                foregroundColor: Colors.black,
                              ),
                              icon: const Icon(Icons.launch_rounded, size: 18),
                              label: const Text('Copy Live URL', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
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
      ),
    );
  }

  Widget _modeButton({
    required String label,
    required IconData icon,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: selected ? Colors.black : null),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: selected ? Colors.black : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArchitectureDiagram(ProjectItem p, Color cardBg) {
    return Container(
      key: const ValueKey('arch_view'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF090E17),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.accentColor.withAlpha(110)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SYSTEM ARCHITECTURE PIPELINE // ${p.id.toUpperCase()}',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: p.accentColor,
            ),
          ),
          const SizedBox(height: 14),
          ...List.generate(p.architectureNodes.length, (i) {
            final isLast = i == p.architectureNodes.length - 1;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.accentColor.withAlpha(90)),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '0${i + 1}',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.bold,
                          color: p.accentColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          p.architectureNodes[i],
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12.5,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const Icon(Icons.check_circle_outline, size: 15, color: Color(0xFF00E5A0)),
                    ],
                  ),
                ),
                if (!isLast)
                  Padding(
                    padding: const EdgeInsets.only(left: 18, top: 2, bottom: 2),
                    child: Icon(Icons.arrow_downward_rounded, size: 16, color: p.accentColor),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildInteractiveMockup(ProjectItem p, Color cardBg) {
    if (p.id == 'proj_gym_01') {
      return Container(
        key: const ValueKey('gym_ui'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.accentColor.withAlpha(90)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('LIVE GYM FLOOR SNAPSHOT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: p.accentColor.withAlpha(35), borderRadius: BorderRadius.circular(6)),
                  child: Text('QR Gate Active', style: TextStyle(fontSize: 11, color: p.accentColor, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _miniMetric('Active Members', '312', p.accentColor),
                const SizedBox(width: 10),
                _miniMetric('Checked-In Now', '48', const Color(0xFF38BDF8)),
                const SizedBox(width: 10),
                _miniMetric('Due This Week', '9', const Color(0xFFFF9F1C)),
              ],
            ),
          ],
        ),
      );
    }

    if (p.id == 'proj_pooja_02') {
      return Container(
        key: const ValueKey('pooja_ui'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.accentColor.withAlpha(90)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('INTERACTIVE RITUAL + SAMAGRI BUNDLER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(backgroundColor: p.accentColor.withAlpha(40), child: Icon(p.icon, color: p.accentColor)),
              title: const Text('Satyanarayan Pooja • Pandit Sharma', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
              subtitle: const Text('Muhurat: 09:30 AM • Marathi / Hindi • Verified', style: TextStyle(fontSize: 12)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Include Complete 24-Item Pooja Samagri Kit', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: const Text('Doorstep delivery 2 hrs before Muhurat', style: TextStyle(fontSize: 11.5)),
              value: _samagriAdded,
              activeThumbColor: p.accentColor,
              onChanged: (v) => setState(() => _samagriAdded = v),
            ),
          ],
        ),
      );
    }

    // Study Room Interactive Seat Matrix
    return Container(
      key: const ValueKey('study_ui'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.accentColor.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('TAP A CABIN SEAT TO TEST RESERVATION', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              Text('Selected: Cabin #$_selectedStudySeat', style: TextStyle(fontSize: 11.5, color: p.accentColor, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(12, (idx) {
              final seatNum = idx + 1;
              final occupied = seatNum == 2 || seatNum == 6 || seatNum == 9;
              final isSelected = seatNum == _selectedStudySeat;
              return InkWell(
                onTap: occupied ? null : () => setState(() => _selectedStudySeat = seatNum),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 44,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: occupied
                        ? Colors.red.withAlpha(45)
                        : isSelected
                            ? p.accentColor
                            : p.accentColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    occupied ? 'BUSY' : 'S$seatNum',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: occupied
                          ? Colors.redAccent
                          : isSelected
                              ? Colors.black
                              : null,
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _miniMetric(String label, String val, Color c) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: c.withAlpha(22),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(val, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: c)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}