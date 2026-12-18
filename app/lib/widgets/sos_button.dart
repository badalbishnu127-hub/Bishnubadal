import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// Large SOS button. Must be held for [hold] to avoid pocket presses.
class SosButton extends StatefulWidget {
  final String label;
  final String sub;
  final VoidCallback onTriggered;
  final Duration hold;
  const SosButton({
    super.key,
    required this.label,
    required this.sub,
    required this.onTriggered,
    this.hold = const Duration(seconds: 2),
  });

  @override
  State<SosButton> createState() => _SosButtonState();
}

class _SosButtonState extends State<SosButton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.hold)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        HapticFeedback.heavyImpact();
        widget.onTriggered();
        _c.reset();
      }
    });

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${widget.label}. ${widget.sub}',
      child: GestureDetector(
        onTapDown: (_) {
          HapticFeedback.mediumImpact();
          _c.forward();
        },
        onTapUp: (_) => _c.reverse(),
        onTapCancel: () => _c.reverse(),
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => SizedBox(
            width: 230,
            height: 230,
            child: Stack(alignment: Alignment.center, children: [
              Container(
                width: 230,
                height: 230,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: C.sos.withValues(alpha: 0.12 + 0.2 * _c.value),
                ),
              ),
              SizedBox(
                width: 214,
                height: 214,
                child: CircularProgressIndicator(
                  value: _c.value,
                  strokeWidth: 8,
                  color: Colors.white,
                  backgroundColor: Colors.transparent,
                ),
              ),
              Container(
                width: 190,
                height: 190,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [C.sos, C.sosDeep]),
                  boxShadow: [BoxShadow(color: C.sos, blurRadius: 40, spreadRadius: -6)],
                ),
                alignment: Alignment.center,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('SOS',
                      style: TextStyle(fontSize: 52, fontWeight: FontWeight.w900, letterSpacing: 2)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Text(widget.label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
