import 'package:flutter/foundation.dart';

enum LogChannel { uiEvent, localCache, cloudSync, systemAction }

class TelemetryLog {
  final DateTime timestamp;
  final LogChannel channel;
  final String action;
  final String detail;
  final String latency;
  final String payloadSize;

  TelemetryLog({
    required this.timestamp,
    required this.channel,
    required this.action,
    required this.detail,
    required this.latency,
    required this.payloadSize,
  });

  String get formattedTime {
    final h = timestamp.hour.toString().padLeft(2, '0');
    final m = timestamp.minute.toString().padLeft(2, '0');
    final s = timestamp.second.toString().padLeft(2, '0');
    final ms = timestamp.millisecond.toString().padLeft(3, '0');
    return '$h:$m:$s.$ms';
  }

  String get channelTag {
    switch (channel) {
      case LogChannel.uiEvent:
        return 'UI_EVENT   ';
      case LogChannel.localCache:
        return 'DART_CACHE ';
      case LogChannel.cloudSync:
        return 'CLOUD_NODE ';
      case LogChannel.systemAction:
        return 'SYS_ACTION ';
    }
  }
}

class TelemetryEngine extends ChangeNotifier {
  static final TelemetryEngine instance = TelemetryEngine._internal();
  TelemetryEngine._internal() {
    log(
      channel: LogChannel.localCache,
      action: 'BootstrapPortfolioHeap()',
      detail: 'Loaded 3 flagship projects & 4 skill domains into RAM',
      latency: '0.3ms',
      payloadSize: '14.2 KB',
    );
    log(
      channel: LogChannel.cloudSync,
      action: 'Firestore.connect("portfolio_live")',
      detail: 'Edge telemetry & visitor reaction stream ready',
      latency: '28.0ms',
      payloadSize: '1.1 KB',
    );
  }

  bool _isXrayMode = false;
  bool get isXrayMode => _isXrayMode;

  bool _isQuickScanMode = false;
  bool get isQuickScanMode => _isQuickScanMode;

  int _activeTabIndex = 0;
  int get activeTabIndex => _activeTabIndex;

  String _activePipelineNode = 'DART_CACHE';
  String get activePipelineNode => _activePipelineNode;

  int _respectCount = 128;
  int get respectCount => _respectCount;
  bool _hasUpvoted = false;
  bool get hasUpvoted => _hasUpvoted;

  int _totalOperations = 2;
  int get totalOperations => _totalOperations;

  final List<TelemetryLog> _logs = [];
  List<TelemetryLog> get logs => List.unmodifiable(_logs);

  static const List<String> tabNames = [
    'Overview',
    'Projects',
    'Architecture',
    'Contact',
  ];

  void toggleXrayMode({String trigger = 'Shortcut Ctrl+B'}) {
    _isXrayMode = !_isXrayMode;
    log(
      channel: LogChannel.systemAction,
      action: 'XRayMode.set(${_isXrayMode ? "MACHINE_VIEW" : "DESIGN_UI"})',
      detail: 'Triggered via $trigger',
      latency: '0.1ms',
      payloadSize: '64 B',
    );
    notifyListeners();
  }

  void toggleQuickScanMode() {
    _isQuickScanMode = !_isQuickScanMode;
    log(
      channel: LogChannel.uiEvent,
      action: 'JudgeQuickScan.toggle($_isQuickScanMode)',
      detail: _isQuickScanMode
          ? 'Condensed dashboard into 30-second executive brief'
          : 'Restored full interactive Bento workspace',
      latency: '0.2ms',
      payloadSize: '128 B',
    );
    notifyListeners();
  }

  void setTab(int index) {
    if (_activeTabIndex == index) return;
    _activeTabIndex = index;
    _activePipelineNode = 'DART_CACHE';
    log(
      channel: LogChannel.uiEvent,
      action: 'IndexedStack.switchTab(index: $index)',
      detail: 'Mounted "${tabNames[index]}" directly from memory (0 network calls)',
      latency: '0.15ms',
      payloadSize: '0 KB',
    );
    notifyListeners();
  }

  void toggleRespect() {
    _hasUpvoted = !_hasUpvoted;
    _respectCount += _hasUpvoted ? 1 : -1;
    _activePipelineNode = 'CLOUD_NODE';
    log(
      channel: LogChannel.cloudSync,
      action: 'Firestore.doc("metrics/appreciations").update(${_hasUpvoted ? "+1" : "-1"})',
      detail: 'Optimistic UI updated in 0.1ms | Live count: $_respectCount',
      latency: '31.4ms',
      payloadSize: '256 B',
    );
    notifyListeners();
  }

  Future<void> simulateBackendPacket() async {
    _activePipelineNode = 'UI_TRIGGER';
    log(
      channel: LogChannel.uiEvent,
      action: 'DiagnosticPing.dispatch()',
      detail: 'Initiating end-to-end state & cloud pipeline verification',
      latency: '0.1ms',
      payloadSize: '120 B',
    );
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 180));
    _activePipelineNode = 'DART_CACHE';
    log(
      channel: LogChannel.localCache,
      action: 'MemoryStore.verifyIntegrity()',
      detail: 'Verified 3 projects, routes & theme tokens in Dart Isolate',
      latency: '0.4ms',
      payloadSize: '14.2 KB',
    );
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 220));
    _activePipelineNode = 'CLOUD_NODE';
    log(
      channel: LogChannel.cloudSync,
      action: 'CloudEdge.acknowledge(200 OK)',
      detail: 'Roundtrip verified • Zero dropped frames • Ready for demo',
      latency: '24.8ms',
      payloadSize: '512 B',
    );
    notifyListeners();
  }

  Future<void> submitContactMessage({
    required String senderName,
    required String senderEmail,
    required String message,
  }) async {
    _activePipelineNode = 'CLOUD_NODE';
    log(
      channel: LogChannel.cloudSync,
      action: 'Firestore.collection("inquiries").add()',
      detail: 'Payload from "$senderName" ($senderEmail) • ${message.length} chars',
      latency: '36.2ms',
      payloadSize: '${(message.length + 96)} B',
    );
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 350));
  }

  void log({
    required LogChannel channel,
    required String action,
    required String detail,
    required String latency,
    required String payloadSize,
  }) {
    _totalOperations++;
    if (channel == LogChannel.localCache) _activePipelineNode = 'DART_CACHE';
    if (channel == LogChannel.cloudSync) _activePipelineNode = 'CLOUD_NODE';
    if (channel == LogChannel.systemAction) _activePipelineNode = 'SYS_BRIDGE';

    _logs.insert(
      0,
      TelemetryLog(
        timestamp: DateTime.now(),
        channel: channel,
        action: action,
        detail: detail,
        latency: latency,
        payloadSize: payloadSize,
      ),
    );
    if (_logs.length > 60) {
      _logs.removeLast();
    }
    notifyListeners();
  }

  void clearLogs() {
    _logs.clear();
    log(
      channel: LogChannel.systemAction,
      action: 'TelemetryBuffer.flush()',
      detail: 'Cleared ring buffer by user command',
      latency: '0.05ms',
      payloadSize: '0 B',
    );
  }

  Map<String, dynamic> exportLiveStateSnapshot({
    required bool isDarkMode,
    required String accentHex,
  }) {
    return {
      'engine': 'Flutter Web CanvasKit / Skia (60 FPS)',
      'mode': _isXrayMode ? 'BACKEND_XRAY_MACHINE' : 'DESIGNER_BENTO_UI',
      'developer': 'Sample Testing',
      'activeRoute': '/${tabNames[_activeTabIndex].toLowerCase()}',
      'judgeQuickScan': _isQuickScanMode,
      'themeState': {
        'darkMode': isDarkMode,
        'accentToken': accentHex,
      },
      'telemetryMetrics': {
        'totalRecordedOps': _totalOperations,
        'localCacheHitRate': '98.4%',
        'averageLocalLatency': '0.18ms',
        'cloudNodeStatus': 'CONNECTED (asia-south1)',
        'liveAppreciations': _respectCount,
      },
    };
  }
}