class Book {
  final String id;
  final String title;
  final String author;
  final String filePath;
  final String? coverPath;
  final String format; // 'pdf', 'epub', 'fb2'
  final DateTime dateAdded;
  final int totalPages;
  final int currentPage;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.filePath,
    this.coverPath,
    required this.format,
    required this.dateAdded,
    this.totalPages = 0,
    this.currentPage = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'filePath': filePath,
      'coverPath': coverPath,
      'format': format,
      'dateAdded': dateAdded.millisecondsSinceEpoch,
      'totalPages': totalPages,
      'currentPage': currentPage,
    };
  }

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      filePath: map['filePath'] ?? '',
      coverPath: map['coverPath'],
      format: map['format'] ?? '',
      dateAdded: DateTime.fromMillisecondsSinceEpoch(map['dateAdded']),
      totalPages: map['totalPages']?.toInt() ?? 0,
      currentPage: map['currentPage']?.toInt() ?? 0,
    );
  }
}