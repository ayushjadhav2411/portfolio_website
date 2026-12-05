import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/telemetry_engine.dart';
import '../data/portfolio_data.dart';

class CommandAction {
  final String title;
  final String subtitle;
  final IconData icon;
  final String shortcut;
  final VoidCallback onExecute;

  CommandAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.shortcut,
    required this.onExecute,
  });
}

class CommandPaletteDialog extends StatefulWidget {
  final Color accentColor;
  final VoidCallback onToggleTheme;
  final void Function(ProjectItem project) onOpenProject;

  const CommandPaletteDialog({
    super.key,
    required this.accentColor,
    required this.onToggleTheme,
    required this.onOpenProject,
  });

  @override
  State<CommandPaletteDialog> createState() => _CommandPaletteDialogState();
}

class _CommandPaletteDialogState extends State<CommandPaletteDialog> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  List<CommandAction> get _allActions {
    final telemetry = TelemetryEngine.instance;
    return [
      CommandAction(
        title: 'Toggle Backend X-Ray Machine Mode',
        subtitle: 'Inspect live execution logs, JSON heap & data pipeline',
        icon: Icons.memory_rounded,
        shortcut: 'Ctrl + B',
        onExecute: () => telemetry.toggleXrayMode(trigger: 'Command Palette'),
      ),
      CommandAction(
        title: 'Toggle Judge Quick-Scan Mode',
        subtitle: 'Condense dashboard into a 30-second executive brief',
        icon: Icons.bolt_rounded,
        shortcut: 'QUICK',
        onExecute: () => telemetry.toggleQuickScanMode(),
      ),
      CommandAction(
        title: 'Open Project: Gym Management App',
        subtitle: 'QR check-ins, automated renewal tracking & trainer dashboard',
        icon: Icons.fitness_center_rounded,
        shortcut: 'PROJ 1',
        onExecute: () => widget.onOpenProject(PortfolioData.projects[0]),
      ),
      CommandAction(
        title: 'Open Project: Poojari Booking & Pooja Samagri Platform',
        subtitle: 'Ritual Pandit scheduling + 1-click Samagri kit commerce',
        icon: Icons.temple_hindu_rounded,
        shortcut: 'PROJ 2',
        onExecute: () => widget.onOpenProject(PortfolioData.projects[1]),
      ),
      CommandAction(
        title: 'Open Project: Study Room Management App',
        subtitle: 'Interactive floor seat map, shift passes & QR study logs',
        icon: Icons.menu_book_rounded,
        shortcut: 'PROJ 3',
        onExecute: () => widget.onOpenProject(PortfolioData.projects[2]),
      ),
      CommandAction(
        title: 'Copy Developer Email Address',
        subtitle: PortfolioData.email,
        icon: Icons.copy_rounded,
        shortcut: '0ms',
        onExecute: () {
          Clipboard.setData(const ClipboardData(text: PortfolioData.email));
          telemetry.log(
            channel: LogChannel.systemAction,
            action: 'Clipboard.setData("${PortfolioData.email}")',
            detail: 'Copied email via Command Palette',
            latency: '0.1ms',
            payloadSize: '32 B',
          );
        },
      ),
      CommandAction(
        title: 'Go to Overview Dashboard',
        subtitle: 'Bento grid summary, live stats & interactive sandbox',
        icon: Icons.dashboard_rounded,
        shortcut: 'TAB 1',
        onExecute: () => telemetry.setTab(0),
      ),
      CommandAction(
        title: 'Go to All Projects',
        subtitle: 'Explore UI previews & system architecture diagrams',
        icon: Icons.apps_rounded,
        shortcut: 'TAB 2',
        onExecute: () => telemetry.setTab(1),
      ),
      CommandAction(
        title: 'Go to System Architecture & Tech Stack',
        subtitle: 'Inspect engineering decisions & performance strategy',
        icon: Icons.account_tree_rounded,
        shortcut: 'TAB 3',
        onExecute: () => telemetry.setTab(2),
      ),
      CommandAction(
        title: 'Switch Dark / Light Theme',
        subtitle: 'Toggle adaptive surface palette',
        icon: Icons.brightness_6_rounded,
        shortcut: 'THEME',
        onExecute: widget.onToggleTheme,
      ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filtered = _allActions.where((a) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return a.title.toLowerCase().contains(q) || a.subtitle.toLowerCase().contains(q);
    }).toList();

    return Dialog(
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: widget.accentColor.withAlpha(120)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580, maxHeight: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (val) => setState(() => _query = val),
                decoration: InputDecoration(
                  hintText: 'Type a command, project, or action...',
                  prefixIcon: Icon(Icons.search_rounded, color: widget.accentColor),
                  suffixIcon: Container(
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('ESC', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                  border: InputBorder.none,
                ),
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  return ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: widget.accentColor.withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(item.icon, size: 18, color: widget.accentColor),
                    ),
                    title: Text(
                      item.title,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    subtitle: Text(
                      item.subtitle,
                      style: const TextStyle(fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.shortcut,
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      item.onExecute();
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