import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/telemetry_engine.dart';
import 'data/portfolio_data.dart';
import 'screens/dashboard_screen.dart';
import 'widgets/command_palette.dart';
import 'widgets/project_drawer.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PortfolioFestApp());
}

class PortfolioFestApp extends StatefulWidget {
  const PortfolioFestApp({super.key});

  @override
  State<PortfolioFestApp> createState() => _PortfolioFestAppState();
}

class _PortfolioFestAppState extends State<PortfolioFestApp> {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  bool _isDarkMode = true;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleGlobalShortcuts);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleGlobalShortcuts);
    super.dispose();
  }

  bool _handleGlobalShortcuts(KeyEvent event) {
    if (event is! KeyDownEvent) return false;

    final isModifierPressed =
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed;

    // Ctrl + B / Cmd + B -> Toggle Inline Machine Process Inspector
    if (isModifierPressed && event.logicalKey == LogicalKeyboardKey.keyB) {
      TelemetryEngine.instance.toggleBackendMode();
      return true;
    }

    // Ctrl + K / Cmd + K -> Open Quick Command Palette
    if (isModifierPressed && event.logicalKey == LogicalKeyboardKey.keyK) {
      final ctx = _navKey.currentContext;
      if (ctx != null) {
        showDialog(
          context: ctx,
          builder: (_) => CommandPaletteDialog(
            onToggleTheme: _toggleTheme,
            onOpenProject: _openProjectFromShortcut,
          ),
        );
      }
      return true;
    }

    return false;
  }

  void _toggleTheme() {
    setState(() => _isDarkMode = !_isDarkMode);
    TelemetryEngine.instance.logEvent(
      'THEME: switched to ${_isDarkMode ? "dark" : "light"}',
    );
  }

  void _openProjectFromShortcut(ProjectItem project) {
    final ctx = _navKey.currentContext;
    if (ctx == null) return;
    TelemetryEngine.instance.setDrawerProject(project.id);
    showGeneralDialog(
      context: ctx,
      barrierDismissible: true,
      barrierLabel: 'Project Architecture Drawer',
      barrierColor: const Color(0xFF09100C).withAlpha(178),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => ProjectDetailDrawer(project: project),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navKey,
      debugShowCheckedModeBanner: false,
      title: '${PortfolioData.developerName} — App & Web Developer',
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF4FBF4),
        colorSchemeSeed: const Color(0xFF006C49),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0E1511),
        colorSchemeSeed: const Color(0xFF4EDEA3),
      ),
      home: DashboardScreen(
        isDarkMode: _isDarkMode,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}