import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_theme.dart';
import 'app_notification.dart';

/// Wraps the whole app and renders active [AppNotifier] notifications as a
/// stack of cards anchored top-right, animating in/out — the toast
/// equivalent of a design system's notification component, styled
/// differently per [AppNotificationType].
class NotificationOverlay extends StatefulWidget {
  final AppNotifier notifier;
  final Widget child;

  const NotificationOverlay({super.key, required this.notifier, required this.child});

  @override
  State<NotificationOverlay> createState() => _NotificationOverlayState();
}

class _NotificationOverlayState extends State<NotificationOverlay> {
  final _listKey = GlobalKey<AnimatedListState>();
  final List<AppNotification> _shown = [];

  @override
  void initState() {
    super.initState();
    widget.notifier.addListener(_syncWithNotifier);
  }

  @override
  void dispose() {
    widget.notifier.removeListener(_syncWithNotifier);
    super.dispose();
  }

  /// [AppNotifier] mutations are always a single append (show) or a single
  /// removal (dismiss/timeout), so a plain index diff is enough to drive
  /// [AnimatedList] without a general-purpose list-diffing algorithm.
  void _syncWithNotifier() {
    final target = widget.notifier.items;

    if (target.length == _shown.length + 1) {
      final added = target.last;
      _shown.add(added);
      _listKey.currentState?.insertItem(_shown.length - 1, duration: const Duration(milliseconds: 220));
      return;
    }

    if (target.length == _shown.length - 1) {
      final removedIndex = _shown.indexWhere((n) => !target.contains(n));
      if (removedIndex == -1) return;
      final removed = _shown.removeAt(removedIndex);
      _listKey.currentState?.removeItem(
        removedIndex,
        (context, animation) => _ToastCard(notification: removed, animation: animation, onDismiss: () {}),
        duration: const Duration(milliseconds: 180),
      );
      return;
    }

    // Defensive fallback for any other shape of change (shouldn't happen
    // given AppNotifier's API, but keeps the overlay from getting stuck
    // out of sync).
    _shown
      ..clear()
      ..addAll(target);
    _listKey.currentState?.setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final maxWidth = (media.size.width - media.padding.right - 24).clamp(0.0, 340.0);
    return Stack(
      children: [
        widget.child,
        Positioned(
          top: media.padding.top + 12,
          right: media.padding.right + 12,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: AnimatedList(
              key: _listKey,
              shrinkWrap: true,
              initialItemCount: _shown.length,
              itemBuilder: (context, index, animation) {
                final notification = _shown[index];
                return _ToastCard(
                  notification: notification,
                  animation: animation,
                  onDismiss: () => widget.notifier.dismiss(notification.id),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ToastCard extends StatelessWidget {
  final AppNotification notification;
  final Animation<double> animation;
  final VoidCallback onDismiss;

  const _ToastCard({required this.notification, required this.animation, required this.onDismiss});

  ({Color color, IconData icon}) get _style {
    switch (notification.type) {
      case AppNotificationType.success:
        return (color: AppColors.success, icon: Icons.check_circle_rounded);
      case AppNotificationType.error:
        return (color: AppColors.danger, icon: Icons.error_rounded);
      case AppNotificationType.warning:
        return (color: AppColors.warning, icon: Icons.warning_rounded);
      case AppNotificationType.info:
        return (color: AppColors.info, icon: Icons.info_rounded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = _style;
    return SizeTransition(
      sizeFactor: animation.drive(CurveTween(curve: Curves.easeOut)),
      child: FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: animation.drive(Tween(begin: const Offset(0.15, 0), end: Offset.zero).chain(CurveTween(curve: Curves.easeOut))),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GestureDetector(
              onTap: onDismiss,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: AppRadius.lgAll,
                  border: Border.all(color: AppColors.inkBorderFaint),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, 8))],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(color: style.color.withValues(alpha: 0.12), shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: Icon(style.icon, color: style.color, size: 17),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(notification.title, style: AppText.manrope(size: 13.5, weight: FontWeight.w700)),
                          if (notification.message != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              notification.message!,
                              style: TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.inkAlpha(0.65)),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: onDismiss,
                      child: Icon(Icons.close_rounded, size: 16, color: AppColors.inkAlpha(0.35)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
