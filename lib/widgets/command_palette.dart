import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/telemetry_engine.dart';
import '../data/portfolio_data.dart';

class CommandPaletteDialog extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final void Function(ProjectItem project) onOpenProject;

  const CommandPaletteDialog({
    super.key,
    required this.onToggleTheme,
    required this.onOpenProject,
  });

  @override
  State<CommandPaletteDialog> createState() => _CommandPaletteDialogState();
}

class _CommandPaletteDialogState extends State<CommandPaletteDialog> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF161D19) : const Color(0xFFEEF6EE);
    final primary = isDark ? const Color(0xFF4EDEA3) : const Color(0xFF006C49);
    final outline = isDark ? const Color(0xFF3C4A42) : const Color(0xFFBBCABF);
    final telemetry = TelemetryEngine.instance;

    final items = [
      (
        'Toggle Backend Mode (Machine Inspector)',
        'Ctrl+B',
        Icons.memory,
        () => telemetry.toggleBackendMode(),
      ),
      (
        'Go to Overview',
        'TAB 1',
        Icons.dashboard_outlined,
        () => telemetry.switchTabByKey('overview'),
      ),
      (
        'Go to Projects (3)',
        'TAB 2',
        Icons.folder_outlined,
        () => telemetry.switchTabByKey('projects'),
      ),
      (
        'Go to Engineering Lab',
        'TAB 3',
        Icons.science_outlined,
        () => telemetry.switchTabByKey('lab'),
      ),
      (
        'Go to Experience & Stack',
        'TAB 4',
        Icons.layers_outlined,
        () => telemetry.switchTabByKey('experience'),
      ),
      (
        'Go to Contact',
        'TAB 5',
        Icons.mail_outline,
        () => telemetry.switchTabByKey('contact'),
      ),
      (
        'Inspect: Gym Management App',
        'PROJ 1',
        Icons.fitness_center,
        () => widget.onOpenProject(PortfolioData.projects[0]),
      ),
      (
        'Inspect: Pandit Booking & Pooja Samagri',
        'PROJ 2',
        Icons.temple_hindu_outlined,
        () => widget.onOpenProject(PortfolioData.projects[1]),
      ),
      (
        'Inspect: Study Room Management App',
        'PROJ 3',
        Icons.menu_book_outlined,
        () => widget.onOpenProject(PortfolioData.projects[2]),
      ),
      (
        'Copy Email (${PortfolioData.email})',
        'COPY',
        Icons.content_copy,
        () {
          Clipboard.setData(const ClipboardData(text: PortfolioData.email));
          telemetry.logEvent('CLIPBOARD: copied ${PortfolioData.email}');
        },
      ),
      (
        'Toggle Dark / Light Theme',
        'THEME',
        Icons.brightness_6_outlined,
        widget.onToggleTheme,
      ),
    ];

    final filtered = items
        .where(
          (i) =>
              _query.isEmpty ||
              i.$1.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();

    return Dialog(
      backgroundColor: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: primary.withAlpha(140)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Jump to section, project, or action...',
                  prefixIcon: Icon(Icons.search, color: primary),
                  border: InputBorder.none,
                ),
              ),
            ),
            Divider(height: 1, color: outline),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: filtered.length,
                itemBuilder: (_, idx) {
                  final entry = filtered[idx];
                  return ListTile(
                    leading: Icon(entry.$3, color: primary, size: 20),
                    title: Text(
                      entry.$1,
                      style: const TextStyle(fontSize: 13.5),
                    ),
                    trailing: Text(
                      entry.$2,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: primary,
                      ),
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      entry.$4();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}