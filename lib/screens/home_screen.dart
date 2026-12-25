import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'book_detail_screen.dart';
import 'librarian_dashboard_screen.dart';
import 'login_screen.dart';
import 'notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'Tout';
  int _navIndex = 0;
  int _loanTabIndex = 0; // 0 = En cours, 1 = Historique

  String _fullName = 'Amine';
  String _email = '';
  String _role = 'Apprenant logé';
  bool _isPriority = true;
  bool _loadingProfile = true;

  final List<String> _categories = [
    'Tout',
    'Électricité',
    'Mécanique',
    'Maintenance',
    'Organisation',
  ];

  final _resources = [
    {
      'title': 'L’essentiel de l’électricité',
      'author': 'Thierry Courthéoux',
      'year': '2023',
      'category': 'Électricité',
      'available': true,
      'badgeColor': const Color(0xFF10366B),
      'description': 'Un guide pratique complet couvrant les bases des circuits électriques, le schéma industriel et les règles de sécurité en atelier de maintenance.',
    },
    {
      'title': 'Réussir sa communication',
      'author': 'Claire Laurent',
      'year': '2022',
      'category': 'Organisation',
      'available': true,
      'badgeColor': const Color(0xFF0F766E),
      'description': 'Méthodes claires pour rédiger des rapports techniques, animer un briefing d’équipe et présenter ses résultats efficacement.',
    },
    {
      'title': 'Maintenance industrielle & sécurité',
      'author': 'M. Ben Salem',
      'year': '2024',
      'category': 'Mécanique',
      'available': true,
      'badgeColor': const Color(0xFF1D4ED8),
      'description': 'Démarches de maintenance préventive et corrective, diagnostic des pannes mécaniques et bonnes pratiques HSE.',
    },
    {
      'title': 'Hydraulique appliquée aux ateliers',
      'author': 'H. Mansouri',
      'year': '2021',
      'category': 'Maintenance',
      'available': false,
      'badgeColor': const Color(0xFFB45309),
      'description': 'Étude des vérins, pompes et distributeurs hydrauliques utilisés dans les équipements de production et de maintenance.',
    },
  ];

  final _activeLoans = [
    {
      'title': 'Diode de puissance',
      'status': 'Retour prévu dans 5 jours',
      'late': false,
    },
    {
      'title': 'La sécurité électrique',
      'status': 'En retard de 2 jours',
      'late': true,
    },
  ];

  final _loanHistory = [
    {
      'title': 'Schémas de câblage industriel',
      'status': 'Rendu le 12 nov. 2026',
      'late': false,
    },
    {
      'title': 'Métrologie mécanique',
      'status': 'Rendu le 28 oct. 2026',
      'late': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) setState(() => _loadingProfile = false);
      return;
    }

    _email = user.email ?? '';

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists && mounted) {
        final data = doc.data()!;
        final role = (data['role'] as String?) ?? 'Apprenant externe';
        setState(() {
          _fullName =
              (data['fullName'] as String?) ?? (user.email ?? 'Utilisateur');
          _email = (data['email'] as String?) ?? _email;
          _role = role;
          _isPriority =
              (data['isPriority'] as bool?) ?? (role == 'Apprenant logé');
        });
      }
    } catch (_) {
      // Garde les valeurs par défaut en cas d'indisponibilité réseau
    } finally {
      if (mounted) setState(() => _loadingProfile = false);
    }
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  void _openBookDetail(Map<String, Object> item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDetailScreen(
          title: item['title'].toString(),
          author: item['author'].toString(),
          category: item['category'].toString(),
          year: item['year'].toString(),
          description: item['description'].toString(),
          available: item['available'] == true,
          coverColor: item['badgeColor'] as Color,
          isPriority: _isPriority,
        ),
      ),
    );
  }

  void _openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NotificationsScreen()),
    );
  }

  void _openLibrarianSpace() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LibrarianDashboardScreen()),
    );
  }

  void _returnLoan(int index) {
    final loan = _activeLoans.removeAt(index);
    setState(() {
      _loanHistory.insert(0, {
        'title': loan['title'] as String,
        'status': 'Rendu aujourd’hui',
        'late': false,
      });
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Retour enregistré pour « ${loan['title']} ».'),
        backgroundColor: const Color(0xFF10366B),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'U';
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin =
        _role.toLowerCase().contains('admin') ||
        _role.toLowerCase().contains('bibliothécaire');

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF10366B),
        elevation: 0.5,
        title: const Row(
          children: [
            Icon(Icons.local_library_rounded, size: 22),
            SizedBox(width: 8),
            Text(
              'CSFM Library+',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            icon: const Icon(Icons.notifications_outlined),
            onPressed: _openNotifications,
          ),
          IconButton(
            tooltip: 'Déconnexion',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: SafeArea(
        child: _loadingProfile
            ? const Center(child: CircularProgressIndicator())
            : _buildCurrentTab(isAdmin),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE0ECFF),
        onDestinationSelected: (idx) => setState(() => _navIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: Color(0xFF10366B)),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book, color: Color(0xFF10366B)),
            label: 'Catalogue',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark, color: Color(0xFF10366B)),
            label: 'Emprunts',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: Color(0xFF10366B)),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentTab(bool isAdmin) {
    if (_navIndex == 1) {
      return _buildCatalogTab();
    }
    if (_navIndex == 2) {
      return _buildLoansTab();
    }
    if (_navIndex == 3) {
      return _buildProfileTab(isAdmin);
    }
    return _buildHomeTab(isAdmin);
  }

  Widget _buildHomeTab(bool isAdmin) {
    final filtered = _resources.where((item) {
      final matchesCategory =
          _selectedCategory == 'Tout' || item['category'] == _selectedCategory;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery =
          q.isEmpty ||
          item['title'].toString().toLowerCase().contains(q) ||
          item['category'].toString().toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bonjour, $_fullName',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _isPriority
                      ? const Color(0xFFFEF3C7)
                      : const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _isPriority ? 'Apprenant Logé • Prioritaire' : _role,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: _isPriority
                        ? const Color(0xFF92400E)
                        : const Color(0xFF374151),
                  ),
                ),
              ),
              if (isAdmin) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: _openLibrarianSpace,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10366B),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Espace Biblio',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Rechercher un livre, un auteur, un ISBN...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final active = cat == _selectedCategory;
                return ChoiceChip(
                  label: Text(cat),
                  selected: active,
                  selectedColor: const Color(0xFF10366B),
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: active ? Colors.white : const Color(0xFF374151),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Ressources populaires',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (context, index) {
              final item = filtered[index];
              final available = item['available'] == true;
              final color = item['badgeColor'] as Color;

              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _openBookDetail(item),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(14),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Icon(
                                Icons.menu_book_rounded,
                                color: Colors.white70,
                                size: 22,
                              ),
                              Text(
                                item['title'].toString(),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['category'].toString(),
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: available
                                    ? const Color(0xFFDCFCE7)
                                    : const Color(0xFFFEE2E2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                available ? 'Disponible' : 'Emprunté',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: available
                                      ? const Color(0xFF166534)
                                      : const Color(0xFF991B1B),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCatalogTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _resources.length,
      itemBuilder: (context, index) {
        final item = _resources[index];
        final available = item['available'] == true;
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
          child: ListTile(
            leading: const Icon(
              Icons.auto_stories_outlined,
              color: Color(0xFF10366B),
            ),
            title: Text(
              item['title'].toString(),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('${item['author']} • ${item['category']}'),
            trailing: Text(
              available ? 'Disponible' : 'Emprunté',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: available ? Colors.green : Colors.red,
              ),
            ),
            onTap: () => _openBookDetail(item),
          ),
        );
      },
    );
  }

  Widget _buildLoansTab() {
    final loans = _loanTabIndex == 0 ? _activeLoans : _loanHistory;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Mes emprunts',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        SegmentedButton<int>(
          segments: [
            ButtonSegment<int>(
              value: 0,
              label: Text('En cours (${_activeLoans.length})'),
            ),
            ButtonSegment<int>(
              value: 1,
              label: Text('Historique (${_loanHistory.length})'),
            ),
          ],
          selected: {_loanTabIndex},
          onSelectionChanged: (set) =>
              setState(() => _loanTabIndex = set.first),
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const Color(0xFF10366B);
              }
              return Colors.white;
            }),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return Colors.white;
              }
              return const Color(0xFF374151);
            }),
          ),
        ),
        const SizedBox(height: 14),
        if (loans.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: const Center(
              child: Text(
                'Aucun emprunt dans cette section.',
                style: TextStyle(color: Color(0xFF6B7280)),
              ),
            ),
          )
        else
          ...List.generate(loans.length, (index) {
            final item = loans[index];
            final late = item['late'] == true;
            final isActive = _loanTabIndex == 0;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: late
                      ? const Color(0xFFFECACA)
                      : const Color(0xFFE5E7EB),
                ),
              ),
              child: ListTile(
                leading: Icon(
                  isActive
                      ? (late
                            ? Icons.warning_amber_rounded
                            : Icons.bookmark_added)
                      : Icons.check_circle_outline,
                  color: late
                      ? const Color(0xFFB91C1C)
                      : const Color(0xFF10366B),
                ),
                title: Text(
                  item['title'].toString(),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  item['status'].toString(),
                  style: TextStyle(
                    color: late
                        ? const Color(0xFFB91C1C)
                        : const Color(0xFF6B7280),
                  ),
                ),
                trailing: isActive
                    ? TextButton(
                        onPressed: () => _returnLoan(index),
                        child: const Text(
                          'Rendre',
                          style: TextStyle(
                            color: Color(0xFF10366B),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    : null,
              ),
            );
          }),
      ],
    );
  }

  Widget _buildProfileTab(bool isAdmin) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: const Color(0xFF10366B),
                child: Text(
                  _initials(_fullName),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _fullName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _role,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    if (_email.isNotEmpty)
                      Text(
                        _email,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(
                value: '${_activeLoans.length + _loanHistory.length}',
                label: 'Emprunts',
              ),
              _StatItem(value: '${_activeLoans.length}', label: 'En cours'),
              _StatItem(value: '${_loanHistory.length}', label: 'Rendus'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ListTile(
          tileColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
          leading: const Icon(
            Icons.notifications_outlined,
            color: Color(0xFF10366B),
          ),
          title: const Text('Mes notifications'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _openNotifications,
        ),
        if (isAdmin) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _openLibrarianSpace,
            icon: const Icon(Icons.admin_panel_settings_outlined),
            label: const Text('Ouvrir l’espace bibliothécaire'),
          ),
        ],
        const SizedBox(height: 18),
        ElevatedButton.icon(
          onPressed: _logout,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFEF2F2),
            foregroundColor: const Color(0xFFB91C1C),
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          icon: const Icon(Icons.logout),
          label: const Text('Se déconnecter'),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;

  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF10366B),
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
        ),
      ],
    );
  }
}
