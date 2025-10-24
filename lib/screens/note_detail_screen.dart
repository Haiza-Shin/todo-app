import 'package:flutter/material.dart';
import 'dart:io';
// Import yang Anda berikan
import '../models/note.dart';
import '../utils/text_formatter.dart';
import '../database/database_helper.dart';

// Catatan: Karena saya tidak memiliki isi dari file Note, TextFormatter, dan DatabaseHelper, 
// saya berasumsi mereka memiliki struktur yang sesuai dengan kebutuhan kode ini.

class NoteDetailScreen extends StatefulWidget {
  final Note note;

  const NoteDetailScreen({super.key, required this.note});

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late Note currentNote;
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    currentNote = widget.note;
  }

  // Helper untuk konversi warna hex
  Color _getColorFromHex(String hexColor) {
    hexColor = hexColor.replaceAll("#", "");
    if (hexColor.length == 6) {
      hexColor = "FF$hexColor";
    }
    return Color(int.parse("0x$hexColor"));
  }

  // Helper untuk format tanggal (Contoh: 22/10/2025 14:01)
  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _toggleChecklist(int lineIndex) async {
    try {
      final newDescription = TextFormatter.toggleChecklistAtPosition(
          currentNote.description, lineIndex);

      final updatedNote = Note(
        id: currentNote.id,
        title: currentNote.title,
        description: newDescription,
        createdAt: currentNote.createdAt,
        updatedAt: DateTime.now(),
        isCompleted: currentNote.isCompleted,
        imagePath: currentNote.imagePath,
        label: currentNote.label,
        color: currentNote.color,
      );

      await _databaseHelper.updateNote(updatedNote);

      setState(() {
        currentNote = updatedNote;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Checklist diperbarui'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 1),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Gagal memperbarui checklist: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showDeleteConfirmation() {
    // Implementasi showDeleteConfirmation (dibiarkan sama)
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.warning_rounded, color: Colors.deepOrange),
              SizedBox(width: 8),
              Text('Hapus Catatan'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Apakah Anda yakin ingin menghapus catatan ini?',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentNote.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currentNote.description.length > 100
                          ? '${currentNote.description.substring(0, 97)}...'
                          : currentNote.description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Aksi ini tidak dapat dibatalkan.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.red,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();

                try {
                  await _databaseHelper.deleteNote(currentNote.id!);

                  if (mounted) {
                    // Kembali ke home screen dengan flag delete
                    Navigator.of(context).pop('deleted');
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('❌ Gagal menghapus catatan: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  // Widget untuk baris informasi yang diperbarui
  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Widget? trailing,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color ?? Colors.deepPurple),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black54,
              fontSize: 14,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  // Widget Card dengan gaya premium
  Widget _buildSectionCard({
    required String title,
    required List<Widget> children,
    IconData? icon,
    Color? noteColor, // Menambahkan parameter untuk warna catatan
  }) {
    final titleColor = noteColor ?? Colors.deepPurple;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 6, // Elevasi sedikit lebih tinggi
      shadowColor: Colors.grey.shade400.withOpacity(0.5),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Icon(icon, color: titleColor, size: 22),
                  ),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: titleColor,
                        ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20, thickness: 1, color: Colors.black12),
            ...children,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final noteColor = _getColorFromHex(currentNote.color);
    final isDarkColor = noteColor.computeLuminance() < 0.5;

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          // 1. SliverAppBar (Header Dinamis)
          SliverAppBar(
            expandedHeight: 180.0,
            floating: true,
            pinned: true,
            snap: true,
            backgroundColor: noteColor, // Warna catatan sebagai latar belakang App Bar
            foregroundColor: isDarkColor ? Colors.white : Colors.black, // Kontras teks
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_rounded),
                onPressed: () {
                  Navigator.of(context).pop('edit');
                },
                tooltip: 'Edit Catatan',
              ),
              IconButton(
                icon: const Icon(Icons.delete_forever_rounded),
                onPressed: _showDeleteConfirmation,
                tooltip: 'Hapus Catatan',
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16, right: 60),
              centerTitle: false,
              title: Text(
                currentNote.title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDarkColor ? Colors.white : Colors.black,
                  decoration: currentNote.isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                  decorationColor: isDarkColor ? Colors.white : Colors.black,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      noteColor.withOpacity(0.8),
                      noteColor.withOpacity(0.5),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          // 2. SliverList (Konten Utama)
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate(
                [
                  // Status & Label Section
                  _buildSectionCard(
                    title: 'Status & Label',
                    icon: Icons.info_outline_rounded,
                    noteColor: noteColor,
                    children: [
                      _buildInfoRow(
                        icon: currentNote.isCompleted
                            ? Icons.task_alt_rounded
                            : Icons.access_time_filled_rounded,
                        label: 'Status',
                        value: currentNote.isCompleted ? 'Selesai' : 'Belum Selesai',
                        color: currentNote.isCompleted ? Colors.green : Colors.deepOrange,
                      ),
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        icon: Icons.label_important_outline_rounded,
                        label: 'Label',
                        value: currentNote.label,
                        color: Colors.deepPurple,
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: noteColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: noteColor.withOpacity(0.5)),
                          ),
                          child: Text(
                            currentNote.label,
                            style: TextStyle(
                              color: noteColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Deskripsi Section
                  _buildSectionCard(
                    title: 'Deskripsi',
                    icon: Icons.description_rounded,
                    noteColor: noteColor,
                    children: [
                      ...TextFormatter.buildInteractiveFormattedText(
                        currentNote.description,
                        baseStyle: TextStyle(
                          fontSize: 16,
                          height: 1.5,
                          color: Colors.black87,
                          decoration: currentNote.isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                          decorationColor: Colors.black54,
                        ),
                        onChecklistToggle: _toggleChecklist,
                      ),
                    ],
                  ),

                  // Image Section
                  if (currentNote.imagePath != null)
                    _buildSectionCard(
                      title: 'Gambar',
                      icon: Icons.image_rounded,
                      noteColor: noteColor,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(currentNote.imagePath!),
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 200,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.broken_image_rounded,
                                      size: 50,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Gambar tidak dapat dimuat',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),

                  // Metadata Section
                  _buildSectionCard(
                    title: 'Informasi Catatan',
                    icon: Icons.access_time_filled_rounded,
                    noteColor: noteColor,
                    children: [
                      _buildInfoRow(
                        icon: Icons.create_rounded,
                        label: 'Dibuat',
                        value: _formatDate(currentNote.createdAt),
                        color: Colors.blueGrey,
                      ),
                      _buildInfoRow(
                        icon: Icons.history_toggle_off_rounded,
                        label: 'Diupdate',
                        value: _formatDate(currentNote.updatedAt),
                        color: Colors.blueGrey,
                      ),
                      _buildInfoRow(
                        icon: Icons.palette_rounded,
                        label: 'Warna',
                        value: currentNote.color,
                        color: Colors.blueGrey,
                        trailing: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: noteColor,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.grey.shade300, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: noteColor.withOpacity(0.4),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30), // Padding tambahan
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}