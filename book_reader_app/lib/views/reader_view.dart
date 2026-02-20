import 'package:flutter/material.dart';
import 'package:book_reader_app/models/book.dart';
import 'package:book_reader_app/models/note.dart';
import 'package:book_reader_app/services/database_service.dart';

class ReaderView extends StatefulWidget {
  final Book book;

  const ReaderView({super.key, required this.book});

  @override
  _ReaderViewState createState() => _ReaderViewState();
}

class _ReaderViewState extends State<ReaderView> {
  // Controls for the toolbar visibility
  bool _showToolbar = true;
  bool _isLoading = true;
  
  // Current page tracking
  int _currentPage = 1;
  int _totalPages = 1;
  
  // Selection and annotation controls
  bool _isSelecting = false;
  String _selectedText = '';
  final TextEditingController _noteController = TextEditingController();
  
  // Notes for the current book
  List<Note> _notes = [];
  
  final DatabaseService _dbService = DatabaseService();

  @override
  void initState() {
    super.initState();
    _loadBookContent();
    _loadNotes();
  }

  Future<void> _loadBookContent() async {
    setState(() {
      _isLoading = true;
    });
    
    // In a real implementation, this would load the book content based on format
    // For now, we'll simulate loading
    await Future.delayed(const Duration(milliseconds: 500));
    
    setState(() {
      _currentPage = widget.book.currentPage;
      _totalPages = widget.book.totalPages > 0 ? widget.book.totalPages : 100; // Default to 100 pages if unknown
      _isLoading = false;
    });
  }

  Future<void> _loadNotes() async {
    try {
      _notes = await _dbService.getNotesByBookId(widget.book.id);
    } catch (e) {
      print('Error loading notes: $e');
    }
  }

  void _toggleToolbar() {
    setState(() {
      _showToolbar = !_showToolbar;
    });
  }

  void _handleTextSelection(String text) {
    setState(() {
      _isSelecting = true;
      _selectedText = text;
    });
  }

  void _showAnnotationOptions() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return DraggableScrollableSheet(
          maxChildSize: 0.6,
          initialChildSize: 0.4,
          minChildSize: 0.3,
          expand: false,
          builder: (BuildContext context, ScrollController scrollController) {
            return Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Annotation Options',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '"$_selectedText"',
                    style: const TextStyle(
                      fontStyle: FontStyle.italic,
                      backgroundColor: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'What would you like to do?',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: [
                      _buildColorButton(Colors.red),
                      _buildColorButton(Colors.blue),
                      _buildColorButton(Colors.green),
                      _buildColorButton(Colors.yellow),
                      _buildColorButton(Colors.purple),
                      _buildColorButton(Colors.orange),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _noteController,
                    decoration: const InputDecoration(
                      labelText: 'Add a note...',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          _saveNote();
                          Navigator.pop(context);
                        },
                        child: const Text('Save Note'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          setState(() {
                            _isSelecting = false;
                            _selectedText = '';
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                        ),
                        child: const Text('Cancel'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildColorButton(Color color) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () {
            // In a real implementation, this would highlight the selected text with the chosen color
            _saveNote();
            Navigator.pop(context);
            setState(() {
              _isSelecting = false;
              _selectedText = '';
            });
          },
          child: null,
        ),
      ),
    );
  }

  Future<void> _saveNote() async {
    if (_noteController.text.isNotEmpty || _selectedText.isNotEmpty) {
      Note note = Note(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        bookId: widget.book.id,
        pageNumber: _currentPage,
        paragraphNumber: 1, // Would be calculated based on actual paragraph
        content: _noteController.text,
        selectedText: _selectedText,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await _dbService.insertNote(note);
      _notes.add(note);
      _noteController.clear();
      
      setState(() {
        _isSelecting = false;
        _selectedText = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Main book content area
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _buildBookContent(),
          
          // Toolbar that can be hidden
          if (_showToolbar)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                        Text(
                          'Page $_currentPage of $_totalPages',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.menu, color: Colors.white),
                          onPressed: () {
                            _showOptionsMenu();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          
          // Bottom toolbar that can be hidden
          if (_showToolbar)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.bookmark_add, color: Colors.white),
                          onPressed: () {
                            _addBookmark();
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.search, color: Colors.white),
                          onPressed: () {
                            _searchInBook();
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.settings, color: Colors.white),
                          onPressed: () {
                            _showSettings();
                          },
                        ),
                        IconButton(
                          icon: Icon(
                            _showToolbar ? Icons.visibility_off : Icons.visibility,
                            color: Colors.white,
                          ),
                          onPressed: _toggleToolbar,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBookContent() {
    // This would actually render the book content based on its format
    // For now, we'll create a mock content display
    
    return GestureDetector(
      onDoubleTap: _toggleToolbar,
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Simulated book content
            Expanded(
              child: SingleChildScrollView(
                child: SelectableText(
                  // This would be replaced with actual book content
                  _generateSampleContent(),
                  style: const TextStyle(fontSize: 16),
                  onSelectionChanged: (selection, cause, value) {
                    if (selection.baseOffset != selection.extentOffset) {
                      String selectedText = _generateSampleContent()
                          .substring(selection.baseOffset, selection.extentOffset);
                      _handleTextSelection(selectedText);
                    }
                  },
                ),
              ),
            ),
            
            // Page navigation controls
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: _currentPage > 1 ? _previousPage : null,
                    child: const Text('Previous'),
                  ),
                  Text('Page $_currentPage of $_totalPages'),
                  ElevatedButton(
                    onPressed: _currentPage < _totalPages ? _nextPage : null,
                    child: const Text('Next'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _generateSampleContent() {
    // In a real implementation, this would return the actual book content
    // For now, we'll return some sample text
    return '''
Chapter 1: The Beginning

It was a bright cold day in April, and the clocks were striking thirteen. Winston Smith, his chin nuzzled into his breast in an effort to escape the vile wind, slipped quickly through the glass doors of Victory Mansions, though not quickly enough to prevent a swirl of gritty dust from entering along with him.

The hallway smelt of boiled cabbage and old rag mats. At one end of it a coloured poster, too large for indoor display, had been tacked to the wall. It depicted simply an enormous face, more than a metre wide: the face of a man of about forty-five, with a heavy black moustache and ruggedly handsome features. Winston made for the stairs. It was no use trying the lift. Even at the best of times it was seldom working, and at present the electric current was cut off during daylight hours. It was part of the economy drive in preparation for Hate Week. The flat was seven flights up, and Winston, who was thirty-nine and had a varicose ulcer above his right ankle, went slowly, resting several times on the way. On each landing, opposite the lift-shaft, the poster with the enormous face gazed from the wall. It was one of those pictures which are so contrived that the eyes follow you about when you move. BIG BROTHER IS WATCHING YOU, the caption beneath it ran.

Inside the flat a fruity voice was reading out a list of figures which had something to do with the production of pig iron in the first quarter of the year 2140. The voice came from an oblong metal plaque like a dulled mirror which formed part of the surface of the right-hand wall. Winston turned a switch and the voice sank somewhat, though the words were still distinguishable. The instrument (the telescreen, it was called) could be dimmed, but there was no way of shutting it off completely.

He moved over to the window: a smallish, frail figure, the meagreness of his body merely emphasized by the blue overalls which were the uniform of the Party. His hair was very fair, his face naturally sanguine, his skin roughened by coarse soap and blunt razor blades and the cold of the winter that had just ended.
''';
  }

  void _previousPage() {
    if (_currentPage > 1) {
      setState(() {
        _currentPage--;
      });
    }
  }

  void _nextPage() {
    if (_currentPage < _totalPages) {
      setState(() {
        _currentPage++;
      });
    }
  }

  void _addBookmark() {
    // Show dialog to add a bookmark
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Add Bookmark'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Bookmark Title',
                ),
                initialValue: 'Page $_currentPage',
              ),
              const SizedBox(height: 16),
              const Text('Select color and icon for this bookmark'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                // Add bookmark logic would go here
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _searchInBook() {
    // Search functionality would go here
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Search in Book'),
          content: TextField(
            decoration: const InputDecoration(
              hintText: 'Enter search term...',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                // Search logic would go here
                Navigator.pop(context);
              },
              child: const Text('Search'),
            ),
          ],
        );
      },
    );
  }

  void _showSettings() {
    // Settings for text size, theme, etc.
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Reading Settings',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildSettingItem(
                icon: Icons.format_size,
                title: 'Font Size',
                subtitle: 'Adjust text size',
                onTap: () => _adjustFontSize(),
              ),
              _buildSettingItem(
                icon: Icons.color_lens,
                title: 'Theme',
                subtitle: 'Light, Dark, Sepia',
                onTap: () => _changeTheme(),
              ),
              _buildSettingItem(
                icon: Icons.text_rotation_none,
                title: 'Line Height',
                subtitle: 'Adjust line spacing',
                onTap: () => _adjustLineHeight(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        onTap: onTap,
      ),
    );
  }

  void _adjustFontSize() {
    // Font size adjustment would go here
    Navigator.pop(context);
  }

  void _changeTheme() {
    // Theme changing would go here
    Navigator.pop(context);
  }

  void _adjustLineHeight() {
    // Line height adjustment would go here
    Navigator.pop(context);
  }

  void _showOptionsMenu() {
    // Additional menu options
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.notes),
                title: const Text('My Notes'),
                onTap: () {
                  Navigator.pop(context);
                  _showNotes();
                },
              ),
              ListTile(
                leading: const Icon(Icons.bookmark),
                title: const Text('Bookmarks'),
                onTap: () {
                  Navigator.pop(context);
                  // Navigate to bookmarks for this book
                },
              ),
              ListTile(
                leading: const Icon(Icons.share),
                title: const Text('Share'),
                onTap: () {
                  Navigator.pop(context);
                  // Share functionality would go here
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showNotes() {
    // Show all notes for this book
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return DraggableScrollableSheet(
          maxChildSize: 0.8,
          initialChildSize: 0.6,
          minChildSize: 0.3,
          expand: false,
          builder: (BuildContext context, ScrollController scrollController) {
            return Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'My Notes',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _notes.isEmpty
                        ? const Center(
                            child: Text(
                              'No notes yet',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            controller: scrollController,
                            itemCount: _notes.length,
                            itemBuilder: (context, index) {
                              Note note = _notes[index];
                              return Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '"${note.selectedText}"',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(note.content),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Page ${note.pageNumber} • ${_formatDateTime(note.createdAt)}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _formatDateTime(DateTime dateTime) {
    // Format the date time for display
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }
}