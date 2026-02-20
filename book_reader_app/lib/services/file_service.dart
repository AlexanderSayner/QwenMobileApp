import 'dart:io';
import 'package:file_picker/file_picker.dart';
import '../models/book.dart';
import 'database_service.dart';

class FileService {
  final DatabaseService _dbService = DatabaseService();

  Future<Book?> pickAndAddBook() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'epub', 'fb2'],
      );

      if (result != null) {
        PlatformFile platformFile = result.files.first;
        
        // Determine file format from extension
        String format = platformFile.extension?.toLowerCase() ?? '';
        if (!['pdf', 'epub', 'fb2'].contains(format)) {
          throw Exception('Unsupported file format. Only PDF, EPUB, and FB2 are supported.');
        }

        // Create a temporary copy of the file in app documents directory
        String fileName = platformFile.name;
        String filePath = await _saveFileToDocuments(platformFile.path!, fileName);

        // Extract title and author from filename (basic implementation)
        String title = _extractTitleFromFilename(fileName);
        String author = _extractAuthorFromFilename(fileName);

        // Create a new book object
        Book book = Book(
          id: DateTime.now().millisecondsSinceEpoch.toString(), // Generate a unique ID
          title: title,
          author: author,
          filePath: filePath,
          coverPath: null, // Cover extraction would require additional processing
          format: format,
          dateAdded: DateTime.now(),
          totalPages: 0, // Will be determined when opening the book
          currentPage: 0,
        );

        // Save book to database
        await _dbService.insertBook(book);

        return book;
      }
    } catch (e) {
      print('Error picking and adding book: $e');
    }
    
    return null;
  }

  Future<String> _saveFileToDocuments(String originalPath, String fileName) async {
    // Get application documents directory
    Directory appDocDir = await getApplicationDocumentsDirectory();
    String newFilePath = '${appDocDir.path}/$fileName';

    // Copy the file to the app's documents directory
    File originalFile = File(originalPath);
    await originalFile.copy(newFilePath);

    return newFilePath;
  }

  String _extractTitleFromFilename(String filename) {
    // Remove extension
    String nameWithoutExt = filename.replaceAll(RegExp(r'\.[^.]*$'), '');
    
    // Replace underscores/dots with spaces
    nameWithoutExt = nameWithoutExt.replaceAll(RegExp(r'[_\.]+'), ' ');
    
    // If there's a pattern like "Author - Title", extract the title part
    List<String> parts = nameWithoutExt.split(' - ');
    if (parts.length > 1) {
      return parts.sublist(1).join(' - ').trim();
    }
    
    return nameWithoutExt.trim();
  }

  String _extractAuthorFromFilename(String filename) {
    // Remove extension
    String nameWithoutExt = filename.replaceAll(RegExp(r'\.[^.]*$'), '');
    
    // Replace underscores/dots with spaces
    nameWithoutExt = nameWithoutExt.replaceAll(RegExp(r'[_\.]+'), ' ');
    
    // If there's a pattern like "Author - Title", extract the author part
    List<String> parts = nameWithoutExt.split(' - ');
    if (parts.length > 1) {
      return parts[0].trim();
    }
    
    // If no clear author-title separation, return empty string or filename
    return '';
  }
  
  Future<List<Book>> getAllBooks() async {
    return await _dbService.getAllBooks();
  }
  
  Future<void> deleteBook(String bookId) async {
    await _dbService.deleteBook(bookId);
  }
}