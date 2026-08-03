import 'package:flutter/material.dart';
import 'dart:collection';

class NotificationBannerProvider {
  static final GlobalKey<OverlayState> _overlayKey = GlobalKey<OverlayState>();
  
  static GlobalKey<OverlayState> get overlayKey => _overlayKey;

  static final Queue<OverlayEntry> _queue = Queue<OverlayEntry>();
  static bool _isShowing = false;

  static void showBanner({
    required String title,
    required String body,
    required VoidCallback onTap,
    Duration duration = const Duration(seconds: 4),
  }) {
    if (_overlayKey.currentState == null) return;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) {
        return Positioned(
          top: MediaQuery.of(context).padding.top + 10,
          left: 16,
          right: 16,
          child: Dismissible(
            key: UniqueKey(),
            direction: DismissDirection.up,
            onDismissed: (_) {
              entry.remove();
              _isShowing = false;
              _showNext();
            },
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  entry.remove();
                  _isShowing = false;
                  onTap();
                  _showNext();
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.notifications_active, color: Colors.blueAccent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text(body, style: const TextStyle(fontSize: 14, color: Colors.black87), maxLines: 2, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    _queue.add(entry);
    _showNext(duration: duration);
  }

  static void _showNext({Duration duration = const Duration(seconds: 4)}) {
    if (_isShowing || _queue.isEmpty) return;

    _isShowing = true;
    final entry = _queue.removeFirst();
    _overlayKey.currentState?.insert(entry);

    Future.delayed(duration, () {
      if (entry.mounted) {
        entry.remove();
        _isShowing = false;
        _showNext(duration: duration);
      }
    });
  }
}
