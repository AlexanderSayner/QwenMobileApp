class Bookmark {
  final String id;
  final String bookId;
  final String title; // User-provided description
  final int pageNumber; // Page number or position in the book
  final int paragraphNumber; // Specific paragraph/sentence/phrase
  final String? note; // Optional note associated with the bookmark
  final ColorType color; // Customizable color for the bookmark
  final IconType icon; // Customizable icon for the bookmark
  final DateTime createdAt;

  Bookmark({
    required this.id,
    required this.bookId,
    required this.title,
    required this.pageNumber,
    required this.paragraphNumber,
    this.note,
    required this.color,
    required this.icon,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookId': bookId,
      'title': title,
      'pageNumber': pageNumber,
      'paragraphNumber': paragraphNumber,
      'note': note,
      'color': color.index,
      'icon': icon.index,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory Bookmark.fromMap(Map<String, dynamic> map) {
    return Bookmark(
      id: map['id'] ?? '',
      bookId: map['bookId'] ?? '',
      title: map['title'] ?? '',
      pageNumber: map['pageNumber']?.toInt() ?? 0,
      paragraphNumber: map['paragraphNumber']?.toInt() ?? 0,
      note: map['note'],
      color: ColorType.values[map['color']],
      icon: IconType.values[map['icon']],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt']),
    );
  }
}

// Enum for customizable bookmark colors
enum ColorType {
  red,
  blue,
  green,
  yellow,
  purple,
  orange,
  pink,
  cyan,
  lime,
  indigo,
}

// Enum for customizable bookmark icons
enum IconType {
  star,
  heart,
  bookmark,
  flag,
  check,
  circle,
  square,
  triangle,
  diamond,
  hexagon,
}