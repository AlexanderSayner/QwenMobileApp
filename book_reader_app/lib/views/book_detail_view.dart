import 'package:flutter/material.dart';
import 'package:book_reader_app/models/book.dart';
import 'package:book_reader_app/models/bookmark.dart';
import 'package:book_reader_app/services/database_service.dart';
import 'reader_view.dart';

class BookDetailView extends StatefulWidget {
  final Book book;

  const BookDetailView({super.key, required this.book});

  @override
  _BookDetailViewState createState() => _BookDetailViewState();
}

class _BookDetailViewState extends State<BookDetailView> {
  List<Bookmark> bookmarks = [];
  bool _isLoading = true;
  
  final DatabaseService _dbService = DatabaseService();

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      bookmarks = await _dbService.getBookmarksByBookId(widget.book.id);
    } catch (e) {
      print('Error loading bookmarks: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book.title),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Book cover/image placeholder
              Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.book,
                  size: 80,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 16),
              
              // Book title
              Text(
                widget.book.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              
              // Author
              Text(
                'by ${widget.book.author}',
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 16),
              
              // Book details
              _buildInfoCard(),
              const SizedBox(height: 16),
              
              // Bookmarks section
              _buildBookmarksSection(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Navigate to reader view
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ReaderView(book: widget.book),
            ),
          );
        },
        icon: const Icon(Icons.read_more),
        label: const Text('Read'),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Book Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            _buildInfoRow('Format', widget.book.format.toUpperCase()),
            _buildInfoRow('Date Added', 
                '${widget.book.dateAdded.day}/${widget.book.dateAdded.month}/${widget.book.dateAdded.year}'),
            _buildInfoRow('Total Pages', widget.book.totalPages.toString()),
            _buildInfoRow('Current Page', widget.book.currentPage.toString()),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Widget _buildBookmarksSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Bookmarks',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    // Add new bookmark functionality
                    _addNewBookmark();
                  },
                ),
              ],
            ),
            _isLoading
                ? const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : bookmarks.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Center(
                          child: Text(
                            'No bookmarks yet',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: bookmarks.length,
                        itemBuilder: (context, index) {
                          return _buildBookmarkItem(bookmarks[index]);
                        },
                      ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookmarkItem(Bookmark bookmark) {
    IconData iconData = _getIconData(bookmark.icon);
    Color color = _getColor(bookmark.color);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color),
              ),
              child: Icon(iconData, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bookmark.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Page ${bookmark.pageNumber}, Para ${bookmark.paragraphNumber}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  if (bookmark.note != null && bookmark.note!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '"${bookmark.note}"',
                        style: const TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, size: 20),
              onSelected: (String action) {
                if (action == 'delete') {
                  _confirmDeleteBookmark(bookmark);
                }
              },
              itemBuilder: (BuildContext context) => [
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconData(IconType iconType) {
    switch (iconType) {
      case IconType.star:
        return Icons.star;
      case IconType.heart:
        return Icons.favorite;
      case IconType.bookmark:
        return Icons.bookmark;
      case IconType.flag:
        return Icons.flag;
      case IconType.check:
        return Icons.check_circle;
      case IconType.circle:
        return Icons.radio_button_unchecked;
      case IconType.square:
        return Icons.crop_square;
      case IconType.triangle:
        return Icons.change_history;
      case IconType.diamond:
        return Icons.diamond;
      case IconType.hexagon:
        return Icons.hexagon;
    }
  }

  Color _getColor(ColorType colorType) {
    switch (colorType) {
      case ColorType.red:
        return Colors.red;
      case ColorType.blue:
        return Colors.blue;
      case ColorType.green:
        return Colors.green;
      case ColorType.yellow:
        return Colors.yellow;
      case ColorType.purple:
        return Colors.purple;
      case ColorType.orange:
        return Colors.orange;
      case ColorType.pink:
        return Colors.pink;
      case ColorType.cyan:
        return Colors.cyan;
      case ColorType.lime:
        return Colors.lime;
      case ColorType.indigo:
        return Colors.indigo;
    }
  }

  void _addNewBookmark() {
    // Placeholder for adding a new bookmark
    // In a real implementation, this would likely navigate to a form or show a modal
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Add Bookmark'),
          content: const Text('Would you like to add a bookmark at the current page?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                // Add a dummy bookmark for now
                Bookmark newBookmark = Bookmark(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  bookId: widget.book.id,
                  title: 'Bookmark at page ${widget.book.currentPage}',
                  pageNumber: widget.book.currentPage,
                  paragraphNumber: 1,
                  note: null,
                  color: ColorType.blue,
                  icon: IconType.bookmark,
                  createdAt: DateTime.now(),
                );
                
                // In a real implementation, we would save this to the database
                // For now just refresh the list to show this placeholder
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteBookmark(Bookmark bookmark) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Bookmark'),
          content: const Text('Are you sure you want to delete this bookmark?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                // Delete bookmark from database
                await _dbService.deleteBookmark(bookmark.id);
                // Refresh the list
                _loadBookmarks();
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}

