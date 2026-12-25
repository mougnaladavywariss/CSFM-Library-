import 'package:flutter/material.dart';

class LibrarianDashboardScreen extends StatefulWidget {
  const LibrarianDashboardScreen({super.key});

  @override
  State<LibrarianDashboardScreen> createState() =>
      _LibrarianDashboardScreenState();
}

class _LibrarianDashboardScreenState extends State<LibrarianDashboardScreen> {
  final _topBooks = [
    {'title': 'L’essentiel de l’électricité', 'count': 42, 'ratio': 0.92},
    {'title': 'Réussir sa communication', 'count': 31, 'ratio': 0.68},
    {'title': 'Guide de maintenance', 'count': 24, 'ratio': 0.52},
  ];

  final _categories = [
    {'label': 'Électricité', 'percent': 42, 'color': const Color(0xFF10366B)},
    {'label': 'Mécanique', 'percent': 28, 'color': const Color(0xFF0F766E)},
    {'label': 'Organisation', 'percent': 18, 'color': const Color(0xFFD97706)},
    {'label': 'Autres', 'percent': 12, 'color': const Color(0xFF6B7280)},
  ];

  final _pendingReservations = [
    {
      'student': 'Amine Diallo',
      'book': 'Réussir sa communication',
      'priority': true,
      'validated': false,
    },
    {
      'student': 'Sara Benali',
      'book': 'L’essentiel de l’électricité',
      'priority': true,
      'validated': false,
    },
    {
      'student': 'Youssef El Amrani',
      'book': 'Guide de maintenance',
      'priority': false,
      'validated': false,
    },
  ];

  int _sectionIndex = 0;

  void _validateReservation(int index) {
    setState(() => _pendingReservations[index]['validated'] = true);
    final student = _pendingReservations[index]['student'];
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Réservation validée pour $student.'),
        backgroundColor: const Color(0xFF10366B),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = _pendingReservations
        .where((r) => r['validated'] != true)
        .length;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF10366B),
        elevation: 0.5,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CSFM Library+',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            Text(
              'ESPACE BIBLIOTHÉCAIRE',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: _sectionIndex == 1
            ? _buildReservationsTab()
            : _buildDashboardTab(pendingCount),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _sectionIndex,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE0ECFF),
        onDestinationSelected: (idx) => setState(() => _sectionIndex = idx),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics, color: Color(0xFF10366B)),
            label: 'Tableau de bord',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.verified_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.verified, color: Color(0xFF10366B)),
            ),
            label: 'Réservations',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardTab(int pendingCount) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Tableau de bord',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Octobre 2026 • Synthèse du centre CSFM Nabeul',
          style: TextStyle(fontSize: 12.5, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 14),

        // KPIs
        Row(
          children: const [
            Expanded(
              child: _KpiCard(
                value: '248',
                label: 'Total emprunts',
                color: Color(0xFF10366B),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _KpiCard(
                value: '8',
                label: 'Retards en cours',
                color: Color(0xFFB91C1C),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _KpiCard(
                value: '96',
                label: 'Ouvrages actifs',
                color: Color(0xFF0F766E),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Les plus empruntés
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Les plus empruntés',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ..._topBooks.map((book) {
                final ratio = book['ratio'] as double;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              book['title'].toString(),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '${book['count']}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF10366B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 8,
                          backgroundColor: const Color(0xFFE5E7EB),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF10366B),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Répartition par catégorie
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Répartition par catégorie',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  SizedBox(
                    width: 96,
                    height: 96,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const SizedBox(
                          width: 96,
                          height: 96,
                          child: CircularProgressIndicator(
                            value: 0.72,
                            strokeWidth: 11,
                            backgroundColor: Color(0xFFE5E7EB),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF10366B),
                            ),
                          ),
                        ),
                        const Text(
                          '248',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF10366B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      children: _categories.map((cat) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: cat['color'] as Color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  cat['label'].toString(),
                                  style: const TextStyle(fontSize: 12.5),
                                ),
                              ),
                              Text(
                                '${cat['percent']}%',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Raccourci réservations à valider
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => _sectionIndex = 1),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F6FF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: Row(
              children: [
                const Icon(Icons.pending_actions, color: Color(0xFF10366B)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '$pendingCount réservation(s) à valider',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF10366B),
                    ),
                  ),
                ),
                const Icon(Icons.arrow_forward, color: Color(0xFF10366B)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReservationsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Réservations à valider',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          margin: const EdgeInsets.symmetric(vertical: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F6FF),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFBFDBFE)),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, color: Color(0xFF10366B), size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Retrait physique uniquement au comptoir du CSFM.',
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF10366B)),
                ),
              ),
            ],
          ),
        ),
        ...List.generate(_pendingReservations.length, (index) {
          final item = _pendingReservations[index];
          final priority = item['priority'] == true;
          final validated = item['validated'] == true;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item['student'].toString(),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: priority
                            ? const Color(0xFFFEF3C7)
                            : const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        priority ? 'Logé • Prioritaire' : 'Externe',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: priority
                              ? const Color(0xFF92400E)
                              : const Color(0xFF374151),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item['book'].toString(),
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF4B5563),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: validated
                        ? null
                        : () => _validateReservation(index),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10366B),
                      foregroundColor: Colors.white,
                    ),
                    icon: Icon(
                      validated ? Icons.check_circle : Icons.check,
                      size: 18,
                    ),
                    label: Text(
                      validated
                          ? 'Retrait validé'
                          : 'Valider la remise au comptoir',
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _KpiCard({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }
}
