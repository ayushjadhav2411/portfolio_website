import 'package:flutter/material.dart';
import '../core/telemetry_engine.dart';
import '../data/portfolio_data.dart';

class ProjectDetailDrawer extends StatelessWidget {
  final ProjectItem project;

  const ProjectDetailDrawer({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF0E1511) : const Color(0xFFF4FBF4);
    final surfaceContainer =
        isDark ? const Color(0xFF1A211D) : const Color(0xFFE8F0E9);
    final primary = isDark ? const Color(0xFF4EDEA3) : const Color(0xFF006C49);
    final onPrimary = isDark ? const Color(0xFF003824) : Colors.white;
    final onSurface =
        isDark ? const Color(0xFFDDE4DD) : const Color(0xFF161D19);
    final onSurfaceVariant =
        isDark ? const Color(0xFFBBCABF) : const Color(0xFF3C4A42);
    final outlineVariant =
        isDark ? const Color(0xFF3C4A42) : const Color(0xFFBBCABF);

    return Align(
      alignment: Alignment.centerRight,
      child: Material(
        color: surface,
        child: Container(
          width: MediaQuery.of(context).size.width > 540
              ? 512
              : MediaQuery.of(context).size.width * 0.94,
          height: double.infinity,
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: outlineVariant)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Header
                      Container(
                        padding: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: outlineVariant),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                project.drawerStack,
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  color: primary,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                TelemetryEngine.instance.setDrawerProject(null);
                                Navigator.of(context).pop();
                              },
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: surfaceContainer,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: outlineVariant),
                                ),
                                child: Icon(
                                  Icons.close,
                                  size: 18,
                                  color: onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Project Title
                      Text(
                        project.title,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.25,
                          color: onSurface,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Problem Solved
                      Text(
                        'PROBLEM SOLVED',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.2,
                          color: onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        project.problem,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: onSurface,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // System Architecture
                      Text(
                        'SYSTEM ARCHITECTURE',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.2,
                          color: onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        project.architecture,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: onSurface,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Key Engineering Trade-Off Box
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: surfaceContainer,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: outlineVariant),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'KEY ENGINEERING TRADE-OFF',
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11,
                                color: primary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              project.tradeoff,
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
                ),
              ),
              const SizedBox(height: 16),

              // Bottom Close Inspector Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    TelemetryEngine.instance.setDrawerProject(null);
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Close Inspector',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}