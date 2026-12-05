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
  Color _accentColor = const Color(0xFF00E5A0);

  static const List<Color> _accentPalette = [
    Color(0xFF00E5A0), // Emerald Cyber
    Color(0xFF38BDF8), // Electric Sky
    Color(0xFFFF9F1C), // Amber Forge
    Color(0xFFC084FC), // Neon Violet
  ];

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
        HardwareKeyboard.instance.isControlPressed || HardwareKeyboard.instance.isMetaPressed;

    // Ctrl + B / Cmd + B -> Toggle Backend X-Ray Machine Interface
    if (isModifierPressed && event.logicalKey == LogicalKeyboardKey.keyB) {
      TelemetryEngine.instance.toggleXrayMode(trigger: 'Global Keybinding Ctrl+B');
      return true;
    }

    // Ctrl + K / Cmd + K -> Open Developer Command Palette
    if (isModifierPressed && event.logicalKey == LogicalKeyboardKey.keyK) {
      final ctx = _navKey.currentContext;
      if (ctx != null) {
        showDialog(
          context: ctx,
          builder: (_) => CommandPaletteDialog(
            accentColor: _accentColor,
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
    TelemetryEngine.instance.log(
      channel: LogChannel.uiEvent,
      action: 'ThemeEngine.setDarkMode($_isDarkMode)',
      detail: 'Switched adaptive color tokens in 0.1ms',
      latency: '0.1ms',
      payloadSize: '32 B',
    );
  }

  void _changeAccent(Color newColor) {
    setState(() => _accentColor = newColor);
    TelemetryEngine.instance.log(
      channel: LogChannel.uiEvent,
      action: 'ThemeEngine.setAccent(#${newColor.toARGB32().toRadixString(16).substring(2).toUpperCase()})',
      detail: 'Updated global accent token across Bento surface',
      latency: '0.1ms',
      payloadSize: '32 B',
    );
  }

  void _openProjectFromShortcut(ProjectItem project) {
    final ctx = _navKey.currentContext;
    if (ctx == null) return;
    showGeneralDialog(
      context: ctx,
      barrierDismissible: true,
      barrierLabel: 'Project Details',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => ProjectDetailDrawer(project: project),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navKey,
      debugShowCheckedModeBanner: false,
      title: '${PortfolioData.developerName} — ${PortfolioData.roleTitle}',
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorSchemeSeed: _accentColor,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: _accentColor,
      ),
      home: DashboardScreen(
        isDarkMode: _isDarkMode,
        accentColor: _accentColor,
        availableAccents: _accentPalette,
        onToggleTheme: _toggleTheme,
        onChangeAccent: _changeAccent,
      ),
    );
  }
}