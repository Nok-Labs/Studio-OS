import 'dart:async';
import 'package:flutter/material.dart';
import 'app_toast.dart';

/// One pending toast. Mutable because its timer and exit state change while it
/// stays in the visible list.
class _ToastEntry {
  _ToastEntry({
    required this.id,
    required this.type,
    required this.title,
    this.description,
    this.actions,
    this.duration,
  });

  final String id;
  final ToastType type;
  final String title;
  final String? description;
  final List<ToastAction>? actions;
  final Duration? duration;

  Timer? timer;
  DateTime? armedAt;
  Duration? armedFor;
  Duration? remaining;
  bool exiting = false;
}

/// Hosts the custom [AppToast] card in a single overlay and owns its lifecycle.
///
/// The card is the design; this class only queues, times, pauses and removes
/// toasts. It keeps one list instead of mirroring an [AnimatedList], so a
/// dismissal can never leave a ghost row or remove the wrong toast.
class ToastManager {
  ToastManager._();
  static final ToastManager instance = ToastManager._();

  static const int maxVisibleToasts = 3;

  final ValueNotifier<List<_ToastEntry>> _toasts = ValueNotifier(const []);
  OverlayEntry? _host;
  OverlayState? _overlay;
  int _nextId = 0;

  void show(
    BuildContext context, {
    required ToastType type,
    required String title,
    String? description,
    List<ToastAction>? actions,
    Duration? duration = const Duration(seconds: 4),
  }) {
    final overlay = Overlay.of(context, rootOverlay: true);
    if (_overlay != overlay) {
      _reset();
      _overlay = overlay;
    }

    if (_toasts.value.length >= maxVisibleToasts) {
      _remove(_toasts.value.first.id);
    }

    final entry = _ToastEntry(
      id: '${_nextId++}',
      type: type,
      title: title,
      description: description,
      actions: actions,
      duration: duration,
    );
    _toasts.value = [..._toasts.value, entry];
    _arm(entry);

    if (_host == null) {
      _host = OverlayEntry(builder: (_) => _ToastHost(manager: this));
      overlay.insert(_host!);
    }
  }

  /// Starts the exit animation. The host removes the entry when it finishes.
  void dismiss(String id) {
    final entry = _entry(id);
    if (entry == null || entry.exiting) return;

    entry.timer?.cancel();
    entry.timer = null;
    entry.exiting = true;
    _toasts.value = [..._toasts.value];
  }

  void _remove(String id) {
    final entry = _entry(id);
    if (entry == null) return;

    entry.timer?.cancel();
    _toasts.value = _toasts.value.where((e) => e.id != id).toList();

    if (_toasts.value.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_toasts.value.isNotEmpty) return;
        final host = _host;
        if (host != null && host.mounted) host.remove();
        _host = null;
      });
    }
  }

  void _arm(_ToastEntry entry) {
    final duration = entry.remaining ?? entry.duration;
    if (duration == null) return;

    entry.remaining = null;
    entry.armedAt = DateTime.now();
    entry.armedFor = duration;
    entry.timer?.cancel();
    entry.timer = Timer(duration, () => dismiss(entry.id));
  }

  void _pause(String id) {
    final entry = _entry(id);
    if (entry == null || entry.exiting || entry.timer == null) return;
    final armedFor = entry.armedFor;
    final armedAt = entry.armedAt;
    if (armedFor == null || armedAt == null) return;

    final left = armedFor - DateTime.now().difference(armedAt);
    entry.remaining = left.isNegative ? Duration.zero : left;
    entry.timer!.cancel();
    entry.timer = null;
  }

  void _resume(String id) {
    final entry = _entry(id);
    if (entry == null || entry.exiting || entry.timer != null) return;
    if (entry.remaining == null) return;
    _arm(entry);
  }

  void _reset() {
    for (final entry in _toasts.value) {
      entry.timer?.cancel();
    }
    _toasts.value = const [];
    final host = _host;
    if (host != null && host.mounted) host.remove();
    _host = null;
  }

  _ToastEntry? _entry(String id) {
    for (final entry in _toasts.value) {
      if (entry.id == id) return entry;
    }
    return null;
  }
}

class _ToastHost extends StatelessWidget {
  const _ToastHost({required this.manager});

  final ToastManager manager;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<_ToastEntry>>(
      valueListenable: manager._toasts,
      builder: (context, toasts, _) {
        if (toasts.isEmpty) return const SizedBox.shrink();

        final mediaQuery = MediaQuery.of(context);
        final isDesktop = mediaQuery.size.width >= 768;
        final bottomPadding = mediaQuery.padding.bottom + (isDesktop ? 24 : 16);

        return Positioned(
          bottom: bottomPadding,
          right: isDesktop ? 24 : 16,
          left: isDesktop ? null : 16,
          child: Material(
            type: MaterialType.transparency,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isDesktop ? 400 : double.infinity,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final entry in toasts)
                    _ToastCard(
                      key: ValueKey(entry.id),
                      entry: entry,
                      onDismiss: () => manager.dismiss(entry.id),
                      onExited: () => manager._remove(entry.id),
                      onPause: () => manager._pause(entry.id),
                      onResume: () => manager._resume(entry.id),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ToastCard extends StatefulWidget {
  const _ToastCard({
    super.key,
    required this.entry,
    required this.onDismiss,
    required this.onExited,
    required this.onPause,
    required this.onResume,
  });

  final _ToastEntry entry;
  final VoidCallback onDismiss;
  final VoidCallback onExited;
  final VoidCallback onPause;
  final VoidCallback onResume;

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  late final Animation<double> _animation = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  bool _exiting = false;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    if (widget.entry.exiting) _playExit();
  }

  @override
  void didUpdateWidget(covariant _ToastCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.entry.exiting) _playExit();
  }

  Future<void> _playExit() async {
    if (_exiting) return;
    _exiting = true;
    await _controller.reverse();
    if (mounted) widget.onExited();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => widget.onPause(),
      onExit: (_) => widget.onResume(),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.25, 0),
          end: Offset.zero,
        ).animate(_animation),
        child: FadeTransition(
          opacity: _animation,
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Semantics(
              liveRegion: true,
              container: true,
              child: AppToast(
                type: widget.entry.type,
                title: widget.entry.title,
                description: widget.entry.description,
                actions: widget.entry.actions,
                onDismiss: widget.onDismiss,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
