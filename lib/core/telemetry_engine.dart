import 'package:flutter/foundation.dart';
import '../data/portfolio_data.dart';

class TelemetryEngine extends ChangeNotifier {
  static final TelemetryEngine instance = TelemetryEngine._internal();

  TelemetryEngine._internal() {
    _logs.addAll([
      '[boot] portfolio_shell mounted (1.1ms)',
      '[auth] public_telemetry_mode = true',
    ]);
  }

  static const List<String> tabKeys = [
    'overview',
    'projects',
    'lab',
    'experience',
    'contact',
  ];

  static const List<String> tabLabels = [
    'Overview',
    'Projects (3)',
    'Lab',
    'Experience',
    'Contact',
  ];

  static const Map<String, String> handlerSnippets = {
    'overview':
        'async function loadOverview() {\n  return cache.getOrSet("pranjal:metrics", 60, () => db.metrics());\n}',
    'projects':
        'function filterProjects(list, type) {\n  return type === "all" ? list : list.filter(p => p.type === type);\n}',
    'lab':
        'function toggleSeat(seatId) {\n  state.seats[seatId] = !state.seats[seatId];\n  emitTelemetry("SEAT_MUTATION", seatId);\n}',
    'experience':
        'const stack = { mobile: ["Flutter", "RN"], web: ["Next.js", "Node"] };',
    'contact':
        'navigator.clipboard.writeText("sample@gmail.com");',
  };

  int _activeTabIndex = 0;
  int get activeTabIndex => _activeTabIndex;
  String get activeTabKey => tabKeys[_activeTabIndex];

  bool _backendMode = false;
  bool get backendMode => _backendMode;

  String _projectFilter = 'all';
  String get projectFilter => _projectFilter;

  String? _drawerProjectId;
  String? get drawerProjectId => _drawerProjectId;

  // Interactive Lab: Study Room Seats
  final List<StudySeat> seats = [
    StudySeat(id: 'A1', isOccupied: true),
    StudySeat(id: 'A2', isOccupied: false),
    StudySeat(id: 'A3', isOccupied: true),
    StudySeat(id: 'B1', isOccupied: false),
    StudySeat(id: 'B2', isOccupied: false),
    StudySeat(id: 'B3', isOccupied: true),
  ];

  int get seatsOccupied => seats.where((s) => s.isOccupied).length;

  // Interactive Lab: API Latency Benchmark
  String _latencyReadout = 'Idle';
  String get latencyReadout => _latencyReadout;

  String _latencyMs = '-- ms';
  String get latencyMs => _latencyMs;

  double _latencyBarFraction = 0.0;
  double get latencyBarFraction => _latencyBarFraction;

  final List<String> _logs = [];
  List<String> get logs => List.unmodifiable(_logs);

  void logEvent(String message) {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    final ss = now.second.toString().padLeft(2, '0');
    _logs.insert(0, '[$hh:$mm:$ss] $message');
    if (_logs.length > 14) {
      _logs.removeLast();
    }
    notifyListeners();
  }

  void toggleBackendMode() {
    _backendMode = !_backendMode;
    logEvent(
      _backendMode
          ? 'MODE: CTRL+B -> MACHINE_INSPECTOR_ON'
          : 'MODE: CTRL+B -> UI_MODE',
    );
  }

  void switchTabByIndex(int index) {
    if (index < 0 || index >= tabKeys.length) return;
    _activeTabIndex = index;
    logEvent('ROUTE: /${tabKeys[index]} (0.9ms)');
  }

  void switchTabByKey(String key) {
    final idx = tabKeys.indexOf(key);
    if (idx != -1) {
      switchTabByIndex(idx);
    }
  }

  void setProjectFilter(String filter) {
    _projectFilter = filter;
    logEvent('FILTER: projects=$filter');
  }

  void setDrawerProject(String? id) {
    _drawerProjectId = id;
    if (id != null) {
      logEvent('DRAWER: inspect $id');
    } else {
      notifyListeners();
    }
  }

  void toggleSeat(int index) {
    final seat = seats[index];
    seat.isOccupied = !seat.isOccupied;
    logEvent('SEAT: ${seat.id} -> ${seat.isOccupied ? "OCCUPIED" : "FREE"}');
  }

  void runColdDbQuery() {
    _latencyReadout = 'Cold DB';
    _latencyMs = '44 ms';
    _latencyBarFraction = 0.78;
    logEvent('BENCHMARK: Postgres cold read 44ms');
  }

  void runRedisCacheHit() {
    _latencyReadout = 'Redis Hit';
    _latencyMs = '3 ms';
    _latencyBarFraction = 0.12;
    logEvent('BENCHMARK: Redis cache hit 3ms');
  }

  Map<String, dynamic> buildStatePayload({required bool isDarkMode}) {
    return {
      'tab': activeTabKey,
      'theme': isDarkMode ? 'dark' : 'light',
      'backendMode': _backendMode,
      'filter': _projectFilter,
      'seatsOccupied': seatsOccupied,
    };
  }
}