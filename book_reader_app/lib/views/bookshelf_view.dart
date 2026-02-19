import 'package:flutter/material.dart';
import 'package:book_reader_app/services/file_service.dart';
import 'package:book_reader_app/models/book.dart';
import 'package:book_reader_app/views/upload_view.dart';
import 'package:book_reader_app/views/book_detail_view.dart';

class BookShelfView extends StatefulWidget {
  const BookShelfView({super.key});

  @override
  _BookShelfViewState createState() => _BookShelfViewState();
}

class _BookShelfViewState extends State<BookShelfView> {
  List<Book> books = [];
  bool _isLoading = true;
  ViewMode _currentViewMode = ViewMode.grid;
  SortOption _currentSortOption = SortOption.dateAdded;
  int _gridRows = 2;
  int _gridColumns = 2;
  
  final FileService _fileService = FileService();

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      books = await _fileService.getAllBooks();
      _sortBooks();
    } catch (e) {
      print('Error loading books: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _sortBooks() {
    switch (_currentSortOption) {
      case SortOption.title:
        books.sort((a, b) => a.title.compareTo(b.title));
        break;
      case SortOption.author:
        books.sort((a, b) => a.author.compareTo(b.author));
        break;
      case SortOption.dateAdded:
        books.sort((a, b) => b.dateAdded.compareTo(a.dateAdded)); // Newest first
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookshelf'),
        actions: [
          IconButton(
            icon: Icon(_currentViewMode == ViewMode.list 
                ? Icons.grid_on 
                : Icons.list),
            onPressed: () {
              setState(() {
                _currentViewMode = _currentViewMode == ViewMode.list 
                    ? ViewMode.grid 
                    : ViewMode.list;
              });
            },
          ),
          PopupMenuButton<SortOption>(
            icon: const Icon(Icons.sort),
            onSelected: (SortOption option) {
              setState(() {
                _currentSortOption = option;
                _sortBooks();
              });
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem(
                value: SortOption.title,
                child: Text('Sort by Title'),
              ),
              const PopupMenuItem(
                value: SortOption.author,
                child: Text('Sort by Author'),
              ),
              const PopupMenuItem(
                value: SortOption.dateAdded,
                child: Text('Sort by Date Added'),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => UploadView()),
              ).then((_) {
                _loadBooks(); // Refresh the book list after adding a new book
              });
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : books.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.book_outlined, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'No books yet',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Tap the + button to add your first book',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : _buildBookList(),
    );
  }

  Widget _buildBookList() {
    if (_currentViewMode == ViewMode.list) {
      return ListView.builder(
        itemCount: books.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.all(8.0),
            child: ListTile(
              leading: Container(
                width: 50,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(Icons.book, color: Colors.grey),
              ),
              title: Text(books[index].title),
              subtitle: Text(books[index].author),
              trailing: IconButton(
                icon: const Icon(Icons.more_vert),
                onPressed: () {
                  _showBookOptions(context, books[index]);
                },
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BookDetailView(book: books[index]),
                  ),
                );
              },
            ),
          );
        },
      );
    } else { // Grid view
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _gridColumns,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 0.7, // Taller rectangles for book covers
          ),
          itemCount: books.length,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BookDetailView(book: books[index]),
                  ),
                );
              },
              onLongPress: () {
                _showBookOptions(context, books[index]);
              },
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(8),
                            topRight: Radius.circular(8),
                          ),
                        ),
                        child: const Icon(Icons.book, size: 40, color: Colors.grey),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Flexible(
                              child: Text(
                                books[index].title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Flexible(
                              child: Text(
                                books[index].author,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }
  }

  void _showBookOptions(BuildContext context, Book book) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Edit'),
                onTap: () {
                  Navigator.pop(context);
                  // Edit functionality would go here
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete),
                title: const Text('Delete'),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDeleteBook(context, book);
                },
              ),
              ListTile(
                leading: const Icon(Icons.info),
                title: const Text('Details'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BookDetailView(book: book),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDeleteBook(BuildContext context, Book book) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Book'),
          content: Text('Are you sure you want to delete "${book.title}"?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await _fileService.deleteBook(book.id);
                _loadBooks(); // Refresh the list
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}

enum ViewMode { list, grid }
enum SortOption { title, author, dateAdded }