import 'package:flutter/material.dart';
import '../models/card_model.dart';
import '../repositories/card_repository.dart';

class AddEditCardScreen extends StatefulWidget {
  final int folderId;
  final String suit;
  final CardModel? card;

  const AddEditCardScreen({
    super.key,
    required this.folderId,
    required this.suit,
    this.card,
  });

  @override
  State<AddEditCardScreen> createState() => _AddEditCardScreenState();
}

class _AddEditCardScreenState extends State<AddEditCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final CardRepository _cardRepo = CardRepository();

  late TextEditingController _nameController;
  late TextEditingController _imageController;
  late String _selectedSuit;
  bool _isSaving = false;

  bool get _isEditing => widget.card != null;

  static const List<String> _cardNames = [
    'Ace', '2', '3', '4', '5', '6', '7',
    '8', '9', '10', 'Jack', 'Queen', 'King'
  ];

  static const List<String> _suits = [
    'Hearts', 'Spades', 'Diamonds', 'Clubs'
  ];

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.card?.cardName ?? '');
    _imageController =
        TextEditingController(text: widget.card?.imageUrl ?? '');
    _selectedSuit = widget.card?.suit ?? widget.suit;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final card = CardModel(
        id: widget.card?.id,
        cardName: _nameController.text.trim(),
        suit: _selectedSuit,
        imageUrl: _imageController.text.trim().isEmpty
            ? _buildDefaultImagePath(_nameController.text.trim(), _selectedSuit)
            : _imageController.text.trim(),
        folderId: widget.folderId,
      );

      if (_isEditing) {
        await _cardRepo.updateCard(card);
        _showSnackBar('Card updated!');
      } else {
        await _cardRepo.createCard(card);
        _showSnackBar('Card added!');
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _isSaving = false);
      _showSnackBar('Save failed: $e', isError: true);
    }
  }

  String _buildDefaultImagePath(String name, String suit) {
    const suitSymbols = {
      'Hearts': 'H',
      'Spades': 'S',
      'Diamonds': 'D',
      'Clubs': 'C'
    };
    const nameCodes = {
      'Ace': 'A', '2': '2', '3': '3', '4': '4', '5': '5',
      '6': '6', '7': '7', '8': '8', '9': '9', '10': '0',
      'Jack': 'J', 'Queen': 'Q', 'King': 'K'
    };
    final code = nameCodes[name] ?? name[0];
    final symbol = suitSymbols[suit] ?? 'H';
    return 'assets/cards/$code$symbol.png';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Card' : 'Add Card',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Card preview
              if (_imageController.text.isNotEmpty)
                Center(
                  child: Container(
                    height: 160,
                    width: 110,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: const Offset(0, 4))
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        _imageController.text,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.style,
                              size: 48, color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                ),

              // Card name dropdown
              _SectionLabel(label: 'Card Name'),
              DropdownButtonFormField<String>(
                value: _cardNames.contains(_nameController.text)
                    ? _nameController.text
                    : null,
                decoration: _inputDecoration('Select card name'),
                items: _cardNames
                    .map((name) =>
                        DropdownMenuItem(value: name, child: Text(name)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _nameController.text = value;
                      _imageController.text =
                          _buildDefaultImagePath(value, _selectedSuit);
                    });
                  }
                },
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Please select a card name' : null,
              ),
              const SizedBox(height: 16),

              // Suit dropdown
              _SectionLabel(label: 'Suit'),
              DropdownButtonFormField<String>(
                value: _selectedSuit,
                decoration: _inputDecoration('Select suit'),
                items: _suits
                    .map((s) =>
                        DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedSuit = value;
                      if (_nameController.text.isNotEmpty) {
                        _imageController.text = _buildDefaultImagePath(
                            _nameController.text, value);
                      }
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              // Image path
              _SectionLabel(label: 'Image Path (auto-filled)'),
              TextFormField(
                controller: _imageController,
                decoration: _inputDecoration('assets/cards/AH.png'),
                style: const TextStyle(fontSize: 13),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 32),

              // Save button
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A237E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          _isEditing ? 'Save Changes' : 'Add Card',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),

              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel',
                    style: TextStyle(color: Colors.grey)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
              const BorderSide(color: Color(0xFF1A237E), width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      );
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: Color(0xFF444444)),
      ),
    );
  }
}
