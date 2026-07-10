import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import '../../services/error_messages.dart';

enum AppNotificationType { success, error, warning, info }

@immutable
class AppNotification {
  final int id;
  final AppNotificationType type;
  final String title;
  final String? message;

  AppNotification({required this.type, required this.title, this.message}) : id = _nextId++;

  static int _nextId = 0;
}

/// Central place to raise toast-style notifications from anywhere in the
/// app (screens, but also services if needed) without each call site
/// re-implementing its own SnackBar/dialog. Rendered top-right by
/// [NotificationOverlay], one visual style per [AppNotificationType].
class AppNotifier extends ChangeNotifier {
  final List<AppNotification> _items = [];
  List<AppNotification> get items => List.unmodifiable(_items);

  void show({required AppNotificationType type, required String title, String? message}) {
    final notification = AppNotification(type: type, title: title, message: message);
    _items.add(notification);
    notifyListeners();
    Future.delayed(_durationFor(type), () => dismiss(notification.id));
  }

  void success(String title, {String? message}) => show(type: AppNotificationType.success, title: title, message: message);

  void error(String title, {String? message}) => show(type: AppNotificationType.error, title: title, message: message);

  void warning(String title, {String? message}) => show(type: AppNotificationType.warning, title: title, message: message);

  void info(String title, {String? message}) => show(type: AppNotificationType.info, title: title, message: message);

  /// Convenience for the common `catch (e) { ... }` case: turns any caught
  /// error into an explanatory error toast via [describeError].
  void reportError(Object error, {String title = 'Une erreur est survenue'}) {
    show(type: AppNotificationType.error, title: title, message: describeError(error));
  }

  void dismiss(int id) {
    final removedCount = _items.length;
    _items.removeWhere((n) => n.id == id);
    if (_items.length != removedCount) notifyListeners();
  }

  Duration _durationFor(AppNotificationType type) {
    switch (type) {
      case AppNotificationType.error:
      case AppNotificationType.warning:
        return const Duration(seconds: 6);
      case AppNotificationType.success:
      case AppNotificationType.info:
        return const Duration(seconds: 4);
    }
  }
}

/// Runs a fire-and-forget action (a preference toggle, a save, ...) and
/// turns any failure into an explanatory error toast instead of letting it
/// become an unhandled Future error.
Future<void> guardAction(BuildContext context, Future<void> Function() action, {String? errorTitle}) async {
  try {
    await action();
  } catch (e) {
    if (context.mounted) {
      context.read<AppNotifier>().reportError(e, title: errorTitle ?? 'Une erreur est survenue');
    }
  }
}
