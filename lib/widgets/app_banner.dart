import 'dart:async';
import 'package:flutter/material.dart';

/// Shows a floating banner at the top of the app (over the current screen)
/// and auto-dismisses it after a short delay.
void showAppBanner(
  OverlayState overlay,
  String title,
  String body, {
  String? route,
  IconData icon = Icons.notifications_active_outlined,
  Color color = const Color(0xFF1A6B58),
}) {
  late final OverlayEntry entry;
  void remove() {
    if (entry.mounted) entry.remove();
  }

  entry = OverlayEntry(
    builder: (context) => _AppBanner(title: title, body: body, route: route, icon: icon, color: color, onDismiss: remove),
  );
  overlay.insert(entry);
  Timer(const Duration(seconds: 4), remove);
}

class _AppBanner extends StatefulWidget {
  final String title;
  final String body;
  final String? route;
  final IconData icon;
  final Color color;
  final VoidCallback onDismiss;

  const _AppBanner({required this.title, required this.body, this.route, required this.icon, required this.color, required this.onDismiss});

  @override
  State<_AppBanner> createState() => _AppBannerState();
}

class _AppBannerState extends State<_AppBanner> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _slide = Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _dismiss() {
    _controller.reverse().then((_) => widget.onDismiss());
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: SlideTransition(
          position: _slide,
          child: FadeTransition(
            opacity: _fade,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: GestureDetector(
                onTap: _dismiss,
                child: Material(
                  elevation: 8,
                  borderRadius: BorderRadius.circular(14),
                  color: Colors.white,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: widget.color.withOpacity(0.25)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(color: widget.color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                          alignment: Alignment.center,
                          child: Icon(widget.icon, color: widget.color, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(widget.title, style: const TextStyle(color: Color(0xFF1C1C1E), fontSize: 13, fontWeight: FontWeight.w900)),
                              const SizedBox(height: 2),
                              Text(widget.body, style: const TextStyle(color: Color(0xFF7A7A80), fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.close, color: Color(0xFF7A7A80), size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
