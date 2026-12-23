import 'package:flutter/material.dart';

class BookDetailScreen extends StatefulWidget {
  final String title;
  final String author;
  final String category;
  final String year;
  final String description;
  final bool available;
  final Color coverColor;
  final bool isPriority;

  const BookDetailScreen({
    super.key,
    required this.title,
    required this.author,
    required this.category,
    required this.year,
    required this.description,
    required this.available,
    required this.coverColor,
    required this.isPriority,
  });

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  bool _reserved = false;

  void _reserveBook() {
    if (!widget.available || _reserved) return;

    setState(() => _reserved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Réservation enregistrée pour « ${widget.title} ».'),
        backgroundColor: const Color(0xFF10366B),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canReserve = widget.available && !_reserved;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF10366B),
        elevation: 0.5,
        title: const Row(
          children: [
            Icon(Icons.local_library_rounded, size: 20),
            SizedBox(width: 8),
            Text(
              'CSFM Library+',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Couverture stylisée
              Center(
                child: Container(
                  width: 190,
                  height: 240,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: widget.coverColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: widget.coverColor.withValues(alpha: 0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(
                        Icons.menu_book_rounded,
                        color: Colors.white70,
                        size: 28,
                      ),
                      Text(
                        widget.title,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          height: 1.25,
                        ),
                      ),
                      Text(
                        widget.category,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // Titre & métadonnées
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${widget.author} • ${widget.year} • ${widget.category}',
                style: const TextStyle(
                  fontSize: 13.5,
                  color: Color(0xFF6B7280),
                ),
              ),
              const SizedBox(height: 12),

              // Badge disponibilité
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: widget.available
                          ? const Color(0xFFDCFCE7)
                          : const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.available
                              ? Icons.check_circle_outline
                              : Icons.cancel_outlined,
                          size: 15,
                          color: widget.available
                              ? const Color(0xFF166534)
                              : const Color(0xFF991B1B),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          widget.available ? 'Disponible' : 'Emprunté',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: widget.available
                                ? const Color(0xFF166534)
                                : const Color(0xFF991B1B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_reserved) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0ECFF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Réservé',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF10366B),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 20),

              // À propos
              const Text(
                'À propos de ce livre',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.description,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF4B5563),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),

              // Encart priorité
              if (widget.isPriority)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.star_rounded,
                        color: Color(0xFFB45309),
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Apprenant Logé • Prioritaire',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF92400E),
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Vous bénéficiez de la réservation en ligne prioritaire avec retrait au comptoir du CSFM.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF92400E),
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),

              // Bouton d'action principal
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: canReserve ? _reserveBook : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10366B),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFD1D5DB),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _reserved
                            ? 'Déjà réservé'
                            : (widget.available
                                  ? 'Réserver en ligne'
                                  : 'Indisponible actuellement'),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (canReserve) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, size: 18),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
