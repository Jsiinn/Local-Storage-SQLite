class CardModel {
  final int? id;
  final String cardName;
  final String suit;
  final String imageUrl;
  final int folderId;

  const CardModel({
    this.id,
    required this.cardName,
    required this.suit,
    required this.imageUrl,
    required this.folderId,
  });

  factory CardModel.fromMap(Map<String, dynamic> map) => CardModel(
        id: map['id'] as int?,
        cardName: map['card_name'] as String,
        suit: map['suit'] as String,
        imageUrl: map['image_url'] as String,
        folderId: map['folder_id'] as int,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'card_name': cardName,
        'suit': suit,
        'image_url': imageUrl,
        'folder_id': folderId,
      };

  CardModel copyWith({
    int? id,
    String? cardName,
    String? suit,
    String? imageUrl,
    int? folderId,
  }) =>
      CardModel(
        id: id ?? this.id,
        cardName: cardName ?? this.cardName,
        suit: suit ?? this.suit,
        imageUrl: imageUrl ?? this.imageUrl,
        folderId: folderId ?? this.folderId,
      );

  @override
  String toString() =>
      'CardModel(id: $id, cardName: $cardName, suit: $suit, folderId: $folderId)';
}
