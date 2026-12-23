import 'package:flutter/material.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _today = [
    {
      'title': 'Votre livre vous attend',
      'body': '« Réussir sa communication » est disponible au comptoir. Vous avez 48 h pour le retirer.',
      'time': 'Il y a 2 h',
      'icon': Icons.menu_book_rounded,
      'color': const Color(0xFF10366B),
      'bg': const Color(0xFFE0ECFF),
      'unread': true,
    },
    {
      'title': 'Rappel : retour en retard',
      'body': 'Merci de rapporter « La sécurité électrique » dès que possible à la bibliothèque.',
      'time': 'Il y a 5 h',
      'icon': Icons.warning_amber_rounded,
      'color': const Color(0xFFB45309),
      'bg': const Color(0xFFFEF3C7),
      'unread': true,
    },
  ];

  final _earlier = [
    {
      'title': 'Retour à venir',
      'body': 'Pensez à restituer « Diode de puissance » dans les 5 prochains jours.',
      'time': 'Hier',
      'icon': Icons.schedule_rounded,
      'color': const Color(0xFF1D4ED8),
      'bg': const Color(0xFFDBEAFE),
      'unread': false,
    },
    {
      'title': 'Réservation enregistrée',
      'body': 'Votre demande pour « L’essentiel de l’électricité » a bien été prise en compte.',
      'time': 'Il y a 3 jours',
      'icon': Icons.check_circle_outline,
      'color': const Color(0xFF166534),
      'bg': const Color(0xFFDCFCE7),
      'unread': false,
    },
  ];

  void _markAllAsRead() {
    setState(() {
      for (final n in _today) {
        n['unread'] = false;
      }
      for (final n in _earlier) {
        n['unread'] = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF10366B),
        elevation: 0.5,
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: _markAllAsRead,
            child: const Text(
              'Tout lire',
              style: TextStyle(
                color: Color(0xFF10366B),
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Aujourd’hui',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 10),
            ..._today.map(_buildCard),
            const SizedBox(height: 16),
            const Text(
              'Plus tôt',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 10),
            ..._earlier.map(_buildCard),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> item) {
    final unread = item['unread'] == true;
    final color = item['color'] as Color;
    final bg = item['bg'] as Color;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: unread ? const Color(0xFFF0F6FF) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: unread ? const Color(0xFFBFDBFE) : const Color(0xFFE5E7EB),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(item['icon'] as IconData, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item['title'].toString(),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),
                    if (unread)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF10366B),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item['body'].toString(),
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF4B5563),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item['time'].toString(),
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
