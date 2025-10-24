import 'package:flutter/material.dart';
import '../models/note.dart';
import '../database/database_helper.dart';
import '../widgets/note_list.dart';
import '../widgets/loading_indicator.dart';
import 'add_edit_note_screen.dart';
import 'note_detail_screen.dart';

// Definisi kelas HomeScreen tetap sama
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> _notes = [];
  bool _isLoading = true;
  // Pastikan DatabaseHelper Anda mendukung singleton atau diinisialisasi dengan benar
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  // --- Metode-metode State dan Logic (init, _loadNotes, _addNote, dll.) tetap sama ---

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    print('🔄 Loading notes...');
    setState(() {
      _isLoading = true;
    });

    try {
      // Debug: Print database info sebelum load
      await _databaseHelper.printDatabaseInfo();

      final notes = await _databaseHelper.getNotes();

      setState(() {
        _notes = notes;
        _isLoading = false;
      });

      print('✅ Successfully loaded ${notes.length} notes');
      print(
          '📋 Notes loaded: ${notes.map((n) => '${n.id}: ${n.title}').toList()}');
    } catch (e) {
      print('❌ Error loading notes: $e');
      setState(() {
        _isLoading = false;
      });
      _showError('Gagal memuat catatan');
    }
  }

  void _addNote() async {
    print('➕ Adding new note...');
    // Pastikan AddEditNoteScreen mengembalikan Map<String, dynamic>
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AddEditNoteScreen(),
      ),
    );

    if (result != null && mounted) {
      try {
        final newNote = Note(
          title: result['title'] ?? 'No Title',
          description: result['description'] ?? 'No Description',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          label: result['label'] ?? 'Umum',
          color: result['color'] ?? '#2196F3',
          imagePath: result['imagePath'],
        );

        print('💾 Attempting to save note: ${newNote.title}');
        // Perlu asumsi Note memiliki method toMap()
        // print('💾 Note data: ${newNote.toMap()}');

        final id = await _databaseHelper.insertNote(newNote);
        newNote.id = id;

        print('✅ Note saved with ID: $id');

        await _loadNotes();

        _showSuccess('✅ Catatan berhasil ditambahkan');

        // Debug: Print database info
        await _databaseHelper.printDatabaseInfo();
      } catch (e) {
        print('❌ Error adding note: $e');
        _showError('Gagal menambah catatan: $e');
      }
    }
  }

  void _viewNote(Note note) async {
    print('👁️ Viewing note: ${note.title}');
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => NoteDetailScreen(note: note),
      ),
    );

    if (result == 'edit' && mounted) {
      _editNote(note);
    } else if (result == 'deleted' && mounted) {
      setState(() {
        _notes.removeWhere((n) => n.id == note.id);
      });
      _showSuccess('🗑️ Catatan "${note.title}" dihapus');
    }

    if (mounted) {
      _loadNotes();
    }
  }

  void _editNote(Note note) async {
    print('✏️ Editing note: ${note.title}');
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddEditNoteScreen(note: note),
      ),
    );

    if (result != null && mounted) {
      try {
        // Asumsi Note constructor dapat menerima semua field ini
        final updatedNote = Note(
          id: note.id,
          title: result['title'] ?? note.title,
          description: result['description'] ?? note.description,
          createdAt: note.createdAt,
          updatedAt: DateTime.now(),
          label: result['label'] ?? note.label,
          color: result['color'] ?? note.color,
          imagePath: result['imagePath'] ?? note.imagePath,
          isCompleted: note.isCompleted,
        );

        await _databaseHelper.updateNote(updatedNote);

        setState(() {
          final index = _notes.indexWhere((n) => n.id == note.id);
          if (index != -1) {
            _notes[index] = updatedNote;
          }
        });

        _showSuccess('✅ Catatan berhasil diperbarui');
      } catch (e) {
        print('❌ Error updating note: $e');
        _showError('Gagal memperbarui catatan: $e');
      }
    }
  }

  void _deleteNote(Note note) async {
    try {
      await _databaseHelper.deleteNote(note.id!);

      setState(() {
        _notes.removeWhere((n) => n.id == note.id);
      });

      if (mounted) {
        _showSuccess('🗑️ Catatan dihapus');
      }
    } catch (e) {
      print('❌ Error deleting note: $e');
      if (mounted) {
        _showError('Gagal menghapus catatan: $e');
      }
    }
  }

  void _toggleComplete(Note note, bool isCompleted) async {
    try {
      final updatedNote = Note(
        id: note.id,
        title: note.title,
        description: note.description,
        createdAt: note.createdAt,
        updatedAt: DateTime.now(),
        isCompleted: isCompleted,
        imagePath: note.imagePath,
        label: note.label,
        color: note.color,
      );

      await _databaseHelper.updateNote(updatedNote);

      setState(() {
        final index = _notes.indexWhere((n) => n.id == note.id);
        if (index != -1) {
          _notes[index] = updatedNote;
        }
      });
    } catch (e) {
      print('❌ Error toggling complete: $e');
      if (mounted) {
        _showError('Gagal mengubah status: $e');
      }
    }
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showDeleteAllConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning, color: Color(0xFFFF5252), size: 28),
              SizedBox(width: 12),
              Text('Hapus Semua Catatan'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Apakah Anda yakin ingin menghapus SEMUA catatan (${_notes.length} catatan)?',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFFCDD2)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.error_outline,
                        color: Color(0xFFFF5252), size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Aksi ini tidak dapat dibatalkan dan akan menghapus semua data catatan Anda secara permanen.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFFD32F2F),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child:
                  Text('Batal', style: TextStyle(color: Colors.grey.shade700)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _deleteAllNotes();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF5252),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Hapus Semua',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _deleteAllNotes() async {
    try {
      final deletedCount = _notes.length;

      // Hapus semua catatan dari database
      // Lebih baik memanggil metode di DatabaseHelper untuk menghapus semua,
      // tapi mengikuti implementasi Anda yang lama.
      for (var note in _notes) {
        await _databaseHelper.deleteNote(note.id!);
      }

      setState(() {
        _notes.clear();
      });

      if (mounted) {
        _showSuccess('🗑️ $deletedCount catatan berhasil dihapus');
      }
    } catch (e) {
      print('❌ Error deleting all notes: $e');
      if (mounted) {
        _showError('Gagal menghapus semua catatan: $e');
      }
    }
  }

  void _deleteCompletedNotes() async {
    try {
      final completedNotes = _notes.where((note) => note.isCompleted).toList();

      if (completedNotes.isEmpty) {
        _showError('Tidak ada catatan yang sudah selesai');
        return;
      }

      final shouldDelete = await showDialog<bool>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.check_circle_outline, color: Color(0xFFFFAB40)),
                SizedBox(width: 8),
                Text('Hapus Catatan Selesai'),
              ],
            ),
            content: Text(
              'Hapus ${completedNotes.length} catatan yang sudah selesai?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child:
                    Text('Batal', style: TextStyle(color: Colors.grey.shade700)),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFAB40),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Hapus',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      );

      if (shouldDelete == true) {
        for (var note in completedNotes) {
          await _databaseHelper.deleteNote(note.id!);
        }

        setState(() {
          _notes.removeWhere((note) => note.isCompleted);
        });

        if (mounted) {
          _showSuccess('🗑️ ${completedNotes.length} catatan selesai dihapus');
        }
      }
    } catch (e) {
      print('❌ Error deleting completed notes: $e');
      if (mounted) {
        _showError('Gagal menghapus catatan selesai: $e');
      }
    }
  }

  // --------------------------------------------------------------------------
  // --- Perubahan Desain Utama pada Widget build() ---
  // --------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF00B0FF); // Neon Blue
    const Color secondaryColor = Color(0xFFE0F7FA); // Light Cyan for background

    return Scaffold(
      backgroundColor: secondaryColor,
      appBar: AppBar(
        title: const Text(
          'Catatan Keren',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 8,
        shadowColor: primaryColor.withOpacity(0.5),
        toolbarHeight: 70,
        centerTitle: false,
        actions: [
          if (_notes.isNotEmpty)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz_rounded, size: 30),
              iconSize: 30,
              onSelected: (value) {
                switch (value) {
                  case 'delete_all':
                    _showDeleteAllConfirmation();
                    break;
                  case 'delete_completed':
                    _deleteCompletedNotes();
                    break;
                }
              },
              itemBuilder: (BuildContext context) => [
                const PopupMenuItem<String>(
                  value: 'delete_completed',
                  child: Row(
                    children: [
                      Icon(Icons.archive_outlined,
                          color: Color(0xFFFFAB40), size: 24),
                      SizedBox(width: 12),
                      Text('Hapus yang Selesai',
                          style: TextStyle(fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'delete_all',
                  child: Row(
                    children: [
                      Icon(Icons.auto_delete_outlined,
                          color: Color(0xFFFF5252), size: 24),
                      SizedBox(width: 12),
                      Text('Hapus Semua Catatan',
                          style: TextStyle(fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ],
            ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 30),
            iconSize: 30,
            onPressed: _loadNotes,
            tooltip: 'Refresh Catatan',
            splashRadius: 28,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const LoadingIndicator() // Menggunakan widget dari import
          : _notes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.playlist_add_check,
                          size: 100, color: Colors.grey.shade400),
                      const SizedBox(height: 32),
                      const Text(
                        'Buat Catatan Pertama Anda! 🚀',
                        style: TextStyle(
                          fontSize: 24,
                          color: Colors.black54,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40.0),
                        child: Text(
                          'Kelola tugas dan ide-ide Anda dengan mudah.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadNotes,
                  color: primaryColor,
                  child: NoteList( // Menggunakan widget dari import
                    notes: _notes,
                    onTap: _viewNote,
                    onDelete: _deleteNote,
                    onToggleComplete: _toggleComplete,
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNote,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        tooltip: 'Tambah Catatan Baru',
        icon: const Icon(Icons.add_rounded, size: 30),
        label: const Text(
          'Catatan Baru',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}