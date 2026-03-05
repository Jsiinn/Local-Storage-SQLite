import 'package:flutter/material.dart';
import '../models/folder.dart';
import '../models/card_model.dart';
import '../repositories/card_repository.dart';
import 'add_edit_card_screen.dart';

class CardsScreen extends StatefulWidget {
  final Folder folder;
  const CardsScreen({super.key, required this.folder});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  final CardRepository _cardRepo = CardRepository();
  List<CardModel> _cards = [];
  bool _isLoading = true;

  static const Map<String, Color> _suitColors = {
    'Hearts': Color(0xFFE53935),
    'Spades': Color(0xFF212121),
    'Diamonds': Color(0xFFE53935),
    'Clubs': Color(0xFF212121),
  };

  static const Map<String, String> _suitIcons = {
    'Hearts': '♥',
    'Spades': '♠',
    'Diamonds': '♦',
    'Clubs': '♣',
  };

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  Future<void> _loadCards() async {
    setState(() => _isLoading = true);
    try {
      final cards = await _cardRepo.getCardsByFolder(widget.folder.id!);
      setState(() {
        _cards = cards;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('Error loading cards: $e', isError: true);
    }
  }

  Future<void> _deleteCard(CardModel card) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Card?'),
        content: Text('Delete "${card.cardName} of ${card.suit}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _cardRepo.deleteCard(card.id!);
      _showSnackBar('Card deleted');
      _loadCards();
    } catch (e) {
      _showSnackBar('Delete failed: $e', isError: true);
    }
  }

  Future<void> _navigateToAddEdit({CardModel? card}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditCardScreen(
          folderId: widget.folder.id!,
          suit: widget.folder.folderName,
          card: card,
        ),
      ),
    );
    _loadCards();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Color get _suitColor =>
      _suitColors[widget.folder.folderName] ?? const Color(0xFF455A64);
  String get _suitIcon =>
      _suitIcons[widget.folder.folderName] ?? '🃏';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(
          '$_suitIcon ${widget.folder.folderName}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text(
                '${_cards.length} cards',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _cards.isEmpty
              ? const Center(
                  child: Text(
                    'No cards in this folder.\nTap + to add one.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.7,
                  ),
                  itemCount: _cards.length,
                  itemBuilder: (context, index) {
                    final card = _cards[index];
                    return _CardTile(
                      card: card,
                      suitColor: _suitColor,
                      onEdit: () => _navigateToAddEdit(card: card),
                      onDelete: () => _deleteCard(card),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddEdit(),
        backgroundColor: _suitColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        tooltip: 'Add Card',
      ),
    );
  }
}

class _CardTile extends StatelessWidget {
  final CardModel card;
  final Color suitColor;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CardTile({
    required this.card,
    required this.suitColor,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: suitColor.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
              child: _buildCardImage(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Text(
              card.cardName,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: suitColor,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              GestureDetector(
                onTap: onEdit,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(Icons.edit, size: 16, color: Colors.blue[400]),
                ),
              ),
              GestureDetector(
                onTap: onDelete,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(Icons.delete, size: 16, color: Colors.red[400]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardImage() {
    return Image.asset(
      card.imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.grey[100],
          child: Center(
            child: Text(
              card.cardName[0],
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: suitColor,
              ),
            ),
          ),
        );
      },
    );
  }
}
