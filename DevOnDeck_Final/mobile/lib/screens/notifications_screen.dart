
import 'package:flutter/material.dart';

import '../models/notification_model.dart';
import '../models/user_session.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

class NotificationsScreen extends StatefulWidget {
  final UserSession session;
  final ValueChanged<NotificationModel>? onNotificationTap;

  const NotificationsScreen({
    super.key,
    required this.session,
    this.onNotificationTap,
  });

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationService _service = NotificationService();

  List<NotificationModel> _notifications = [];
  bool _loading = true;
  String? _error;

  int get _nonLues =>
      _notifications.where((n) => !n.lue).length;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final notifications =
          await _service.obtenirNotifications(widget.session);

      if (!mounted) return;

      setState(() {
        _notifications = notifications;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Impossible de charger les notifications.';
        _loading = false;
      });
    }
  }

  Future<void> _ouvrirNotification(
    NotificationModel notification,
  ) async {
    if (!notification.lue) {
      try {
        await _service.marquerCommeLue(
          widget.session,
          notification.id,
        );
      } catch (e) {
        _message('Impossible de mettre à jour la notification.');
        return;
      }
    }

    if (!mounted) return;

    Navigator.of(context).pop();

    widget.onNotificationTap?.call(notification);
  }

  Future<void> _toutMarquerCommeLu() async {
    if (_nonLues == 0) return;

    try {
      await _service.toutMarquerCommeLu(widget.session);
      await _charger();
    } catch (e) {
      _message('Impossible de mettre à jour les notifications.');
    }
  }

  void _message(String texte) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texte)),
    );
  }

  String _date(DateTime? date) {
    if (date == null) return '';

    final local = date.toLocal();

    final jour = local.day.toString().padLeft(2, '0');
    final mois = local.month.toString().padLeft(2, '0');
    final heure = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$jour/$mois/${local.year} à $heure:$minute';
  }

  IconData _icone(String type) {
    switch (type) {
      case 'NOUVELLE_CANDIDATURE':
        return Icons.person_add_alt_1;

      case 'STATUT_CANDIDATURE':
        return Icons.assignment_turned_in_outlined;

      default:
        return Icons.notifications_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes notifications'),
        actions: [
          if (_nonLues > 0)
            TextButton(
              onPressed: _toutMarquerCommeLu,
              child: const Text('Tout lire'),
            ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.fondDegrade,
        ),
        child: _contenu(),
      ),
    );
  }

  Widget _contenu() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _charger,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (_notifications.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_none,
              size: 65,
              color: AppColors.violet,
            ),
            SizedBox(height: 15),
            Text(
              'Aucune notification',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppColors.nuit,
              ),
            ),
            SizedBox(height: 7),
            Text(
              'Vous êtes à jour !',
              style: TextStyle(
                color: AppColors.secondaire,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _charger,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${_notifications.length} notification(s) · $_nonLues non lue(s)',
            style: const TextStyle(
              color: AppColors.secondaire,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),

          for (final notification in _notifications)
            Card(
              color: notification.lue
                  ? Colors.white
                  : AppColors.violetClair,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(14),
                leading: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(
                    _icone(notification.type),
                    color: AppColors.violet,
                  ),
                ),
                title: Text(
                  notification.titre,
                  style: TextStyle(
                    color: AppColors.nuit,
                    fontWeight: notification.lue
                        ? FontWeight.w500
                        : FontWeight.bold,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(notification.message),
                      const SizedBox(height: 8),
                      Text(
                        _date(notification.dateCreation),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondaire,
                        ),
                      ),
                    ],
                  ),
                ),
                trailing: notification.lue
                    ? const Icon(
                        Icons.check,
                        color: Colors.grey,
                      )
                    : const Icon(
                        Icons.circle,
                        color: AppColors.violet,
                        size: 11,
                      ),
                onTap: () => _ouvrirNotification(notification),
              ),
            ),
        ],
      ),
    );
  }
}
