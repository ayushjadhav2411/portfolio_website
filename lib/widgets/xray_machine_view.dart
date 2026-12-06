import 'dart:convert';
import 'package:flutter/material.dart';
import '../core/telemetry_engine.dart';

class XrayMachineView extends StatelessWidget {
  final bool isDarkMode;

  const XrayMachineView({
    super.key,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final telemetry = TelemetryEngine.instance;
    const surfaceLowest = Color(0xFF09100C);
    const surfaceLow = Color(0xFF161D19);
    const surfaceHigh = Color(0xFF242C27);
    const primary = Color(0xFF4EDEA3);
    const secondary = Color(0xFF9ED2B5);
    const accent = Color(0xFFF59E0B);
    const onSurface = Color(0xFFDDE4DD);
    const onSurfaceVariant = Color(0xFFBBCABF);
    const outlineVariant = Color(0xFF3C4A42);

    final stateJson = const JsonEncoder.withIndent('  ').convert(
      telemetry.buildStatePayload(isDarkMode: isDarkMode),
    );
    final handlerCode =
        TelemetryEngine.handlerSnippets[telemetry.activeTabKey] ?? '';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1152),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: surfaceLowest,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: primary),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF10B981).withAlpha(46),
                blurRadius: 30,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Inspector Status Row
              Wrap(
                spacing: 16,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'MACHINE_MODE :: LIVE_PROCESS_INSPECTOR',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 13,
                          color: primary,
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text.rich(
                        TextSpan(
                          text: 'DOM_NODES: ',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            color: onSurfaceVariant,
                          ),
                          children: [
                            TextSpan(
                              text: '148',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Text.rich(
                        TextSpan(
                          text: 'RENDER: ',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            color: onSurfaceVariant,
                          ),
                          children: [
                            TextSpan(
                              text: '0.8ms',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'PRESS ',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: onSurfaceVariant,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: surfaceHigh,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Ctrl+B',
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11,
                                color: onSurface,
                              ),
                            ),
                          ),
                          const Text(
                            ' TO EXIT',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),

              const Divider(color: outlineVariant, height: 24),

              // 3-Column Telemetry Split
              LayoutBuilder(
                builder: (context, constraints) {
                  final isDesktop = constraints.maxWidth >= 900;
                  final col1 = _buildInspectorBox(
                    title: '1. LIVE EVENT STREAM',
                    titleColor: accent,
                    bg: surfaceLow,
                    border: outlineVariant,
                    child: SizedBox(
                      height: 132,
                      child: ListView.separated(
                        itemCount: telemetry.logs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 6),
                        itemBuilder: (_, idx) => Text(
                          telemetry.logs[idx],
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            color: onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  );

                  final col2 = _buildInspectorBox(
                    title: '2. ACTIVE STATE PAYLOAD',
                    titleColor: primary,
                    bg: surfaceLow,
                    border: outlineVariant,
                    child: SizedBox(
                      height: 132,
                      child: SingleChildScrollView(
                        child: SelectableText(
                          stateJson,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            height: 1.5,
                            color: onSurface,
                          ),
                        ),
                      ),
                    ),
                  );

                  final col3 = _buildInspectorBox(
                    title: '3. UNDER-THE-HOOD HANDLER',
                    titleColor: secondary,
                    bg: surfaceLow,
                    border: outlineVariant,
                    child: SizedBox(
                      height: 132,
                      child: SingleChildScrollView(
                        child: SelectableText(
                          handlerCode,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            height: 1.5,
                            color: onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  );

                  if (isDesktop) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: col1),
                        const SizedBox(width: 16),
                        Expanded(child: col2),
                        const SizedBox(width: 16),
                        Expanded(child: col3),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      col1,
                      const SizedBox(height: 12),
                      col2,
                      const SizedBox(height: 12),
                      col3,
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInspectorBox({
    required String title,
    required Color titleColor,
    required Color bg,
    required Color border,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}