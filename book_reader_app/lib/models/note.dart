class Note {
  final String id;
  final String bookId;
  final int pageNumber; // Page number or position in the book
  final int paragraphNumber; // Specific paragraph/sentence/phrase
  final String content; // The note content
  final String selectedText; // The text that was selected when the note was created
  final DateTime createdAt;
  final DateTime updatedAt;

  Note({
    required this.id,
    required this.bookId,
    required this.pageNumber,
    required this.paragraphNumber,
    required this.content,
    required this.selectedText,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookId': bookId,
      'pageNumber': pageNumber,
      'paragraphNumber': paragraphNumber,
      'content': content,
      'selectedText': selectedText,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] ?? '',
      bookId: map['bookId'] ?? '',
      pageNumber: map['pageNumber']?.toInt() ?? 0,
      paragraphNumber: map['paragraphNumber']?.toInt() ?? 0,
      content: map['content'] ?? '',
      selectedText: map['selectedText'] ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt']),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt']),
    );
  }
}