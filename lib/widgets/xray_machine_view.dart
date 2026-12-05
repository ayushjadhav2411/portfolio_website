import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/telemetry_engine.dart';
import '../data/portfolio_data.dart';

class XrayMachineView extends StatefulWidget {
  final Color accentColor;
  final bool isDarkMode;

  const XrayMachineView({
    super.key,
    required this.accentColor,
    required this.isDarkMode,
  });

  @override
  State<XrayMachineView> createState() => _XrayMachineViewState();
}

class _XrayMachineViewState extends State<XrayMachineView> {
  LogChannel? _selectedFilter;

  Color _channelColor(LogChannel channel) {
    switch (channel) {
      case LogChannel.uiEvent:
        return const Color(0xFF38BDF8);
      case LogChannel.localCache:
        return const Color(0xFF00E5A0);
      case LogChannel.cloudSync:
        return const Color(0xFFFF9F1C);
      case LogChannel.systemAction:
        return const Color(0xFFC084FC);
    }
  }

  @override
  Widget build(BuildContext context) {
    final telemetry = TelemetryEngine.instance;
    const bgMatrix = Color(0xFF06090F);
    const panelBg = Color(0xFF0D131F);
    const borderCol = Color(0xFF1E293B);

    final filteredLogs = _selectedFilter == null
        ? telemetry.logs
        : telemetry.logs.where((l) => l.channel == _selectedFilter).toList();

    final prettyJson = const JsonEncoder.withIndent('  ').convert(
      telemetry.exportLiveStateSnapshot(
        isDarkMode: widget.isDarkMode,
        accentHex: '#${widget.accentColor.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
      ),
    );

    return Container(
      color: bgMatrix,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1280),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Machine Header Banner
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: panelBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: widget.accentColor.withAlpha(140), width: 1.2),
                  ),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: widget.accentColor.withAlpha(30),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.memory_rounded, color: widget.accentColor, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'SYSTEM X-RAY // LIVE EXECUTION ENGINE',
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: widget.accentColor,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF00E5A0).withAlpha(30),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: const Color(0xFF00E5A0)),
                                    ),
                                    child: const Text(
                                      'TRANSPARENCY ACTIVE',
                                      style: TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF00E5A0),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Every UI click, RAM cache read, and Cloud Firestore write is exposed in real time. Press Ctrl + B anytime to return to UI mode.',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => telemetry.simulateBackendPacket(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF00E5A0),
                              side: const BorderSide(color: Color(0xFF00E5A0)),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            ),
                            icon: const Icon(Icons.bolt_rounded, size: 18),
                            label: const Text(
                              'Simulate Live Packet',
                              style: TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold),
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => telemetry.toggleXrayMode(trigger: 'Header Exit Button'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: widget.accentColor,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                            icon: const Icon(Icons.visibility_rounded, size: 18),
                            label: const Text(
                              'Exit X-Ray (Ctrl+B)',
                              style: TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Live Data-Flow Pipeline Visualizer
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: panelBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: borderCol),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'LIVE DATA-FLOW PIPELINE (ZERO-LAG HYBRID ARCHITECTURE)',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth > 760;
                          final nodes = [
                            _PipelineNode(
                              code: '01',
                              title: 'Flutter UI Trigger',
                              subtitle: 'Gesture / Ctrl+K / Tab',
                              latency: '< 1ms',
                              isActive: telemetry.activePipelineNode == 'UI_TRIGGER',
                              color: const Color(0xFF38BDF8),
                            ),
                            _PipelineNode(
                              code: '02',
                              title: 'Dart Memory Heap',
                              subtitle: 'PortfolioData (0ms RAM)',
                              latency: '0.18ms',
                              isActive: telemetry.activePipelineNode == 'DART_CACHE',
                              color: const Color(0xFF00E5A0),
                            ),
                            _PipelineNode(
                              code: '03',
                              title: 'System Bridge',
                              subtitle: 'Clipboard / Shortcuts',
                              latency: '0.10ms',
                              isActive: telemetry.activePipelineNode == 'SYS_BRIDGE',
                              color: const Color(0xFFC084FC),
                            ),
                            _PipelineNode(
                              code: '04',
                              title: 'Firebase Cloud Node',
                              subtitle: 'Firestore Inquiries & Likes',
                              latency: '28.4ms',
                              isActive: telemetry.activePipelineNode == 'CLOUD_NODE',
                              color: const Color(0xFFFF9F1C),
                            ),
                          ];

                          if (isWide) {
                            return Row(
                              children: [
                                Expanded(child: nodes[0]),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 6),
                                  child: Icon(Icons.arrow_forward_rounded, color: Color(0xFF475569)),
                                ),
                                Expanded(child: nodes[1]),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 6),
                                  child: Icon(Icons.sync_alt_rounded, color: Color(0xFF475569)),
                                ),
                                Expanded(child: nodes[2]),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 6),
                                  child: Icon(Icons.arrow_forward_rounded, color: Color(0xFF475569)),
                                ),
                                Expanded(child: nodes[3]),
                              ],
                            );
                          }
                          return Column(
                            children: nodes
                                .map((n) => Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: n,
                                    ))
                                .toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Main Split: Left Terminal Stream + Right JSON & Schema Inspector
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isDesktop = constraints.maxWidth > 900;
                    final terminalPanel = _buildTerminalPanel(
                      panelBg: panelBg,
                      borderCol: borderCol,
                      filteredLogs: filteredLogs,
                      telemetry: telemetry,
                    );
                    final inspectorPanel = _buildInspectorPanel(
                      panelBg: panelBg,
                      borderCol: borderCol,
                      prettyJson: prettyJson,
                    );

                    if (isDesktop) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: terminalPanel),
                          const SizedBox(width: 18),
                          Expanded(flex: 2, child: inspectorPanel),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        terminalPanel,
                        const SizedBox(height: 18),
                        inspectorPanel,
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTerminalPanel({
    required Color panelBg,
    required Color borderCol,
    required List<TelemetryLog> filteredLogs,
    required TelemetryEngine telemetry,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: panelBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderCol),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'REAL-TIME EXECUTION STREAM (stdout)',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Wrap(
                spacing: 6,
                children: [
                  _filterChip('ALL', null),
                  _filterChip('UI', LogChannel.uiEvent),
                  _filterChip('RAM', LogChannel.localCache),
                  _filterChip('CLOUD', LogChannel.cloudSync),
                  IconButton(
                    tooltip: 'Clear terminal buffer',
                    onPressed: telemetry.clearLogs,
                    icon: const Icon(Icons.delete_sweep_rounded, color: Color(0xFF94A3B8), size: 18),
                  ),
                ],
              ),
            ],
          ),
          const Divider(color: Color(0xFF1E293B), height: 22),
          Container(
            height: 410,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF04070C),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: ListView.separated(
              itemCount: filteredLogs.length,
              separatorBuilder: (_, __) => const Divider(color: Color(0xFF0F172A), height: 12),
              itemBuilder: (context, index) {
                final item = filteredLogs[index];
                final tagCol = _channelColor(item.channel);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '[${item.formattedTime}]',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: tagCol.withAlpha(28),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item.channelTag.trim(),
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: tagCol,
                            ),
                          ),
                        ),
                        Text(
                          item.action,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        Text(
                          '(${item.latency} • ${item.payloadSize})',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            color: Color(0xFF00E5A0),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Text(
                        '↳ ${item.detail}',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11.5,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, LogChannel? channel) {
    final selected = _selectedFilter == channel;
    return InkWell(
      onTap: () => setState(() => _selectedFilter = channel),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? widget.accentColor.withAlpha(40) : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: selected ? widget.accentColor : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: selected ? widget.accentColor : const Color(0xFF94A3B8),
          ),
        ),
      ),
    );
  }

  Widget _buildInspectorPanel({
    required Color panelBg,
    required Color borderCol,
    required String prettyJson,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: panelBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderCol),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'LIVE MEMORY STATE (JSON)',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: prettyJson));
                  TelemetryEngine.instance.log(
                    channel: LogChannel.systemAction,
                    action: 'Clipboard.copy(LiveStateJSON)',
                    detail: 'Copied serialized runtime state snapshot',
                    latency: '0.1ms',
                    payloadSize: '${prettyJson.length} B',
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Live JSON state copied to clipboard'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                icon: const Icon(Icons.copy_rounded, size: 15),
                label: const Text('Copy JSON', style: TextStyle(fontFamily: 'monospace', fontSize: 12)),
              ),
            ],
          ),
          const Divider(color: Color(0xFF1E293B), height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF04070C),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: SelectableText(
              prettyJson,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 11.5,
                height: 1.45,
                color: Color(0xFF38BDF8),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'MOUNTED PROJECT SCHEMAS IN HEAP',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 8),
          ...PortfolioData.projects.map(
            (p) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF090E17),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF1E293B)),
              ),
              child: Row(
                children: [
                  Icon(p.icon, size: 16, color: p.accentColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${p.id} -> ${p.title}',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11.5,
                        color: Color(0xFFE2E8F0),
                      ),
                    ),
                  ),
                  const Text(
                    'CACHED',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10,
                      color: Color(0xFF00E5A0),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PipelineNode extends StatelessWidget {
  final String code;
  final String title;
  final String subtitle;
  final String latency;
  final bool isActive;
  final Color color;

  const _PipelineNode({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.latency,
    required this.isActive,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isActive ? color.withAlpha(28) : const Color(0xFF090E17),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isActive ? color : const Color(0xFF1E293B),
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'NODE $code',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                latency,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10,
                  color: Color(0xFF00E5A0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              color: Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }
}