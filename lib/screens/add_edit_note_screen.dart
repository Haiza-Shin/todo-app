import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/note.dart'; // Menggunakan import yang disediakan
import '../utils/text_formatter.dart'; // Menggunakan import yang disediakan
import 'dart:io'; // Diperlukan untuk menampilkan File gambar (_imagePath)

class AddEditNoteScreen extends StatefulWidget {
  final Note? note;

  const AddEditNoteScreen({super.key, this.note});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedLabel = 'Umum';
  String _selectedColor = '#2196F3';
  String? _imagePath;
  String _previousText = '';

  final List<String> _labels = [
    'Umum',
    'Pekerjaan',
    'Pribadi',
    'Belanja',
    'Kesehatan'
  ];
  final Map<String, Color> _colors = {
    '#2196F3': Colors.blue.shade300,
    '#4CAF50': Colors.green.shade300,
    '#FF9800': Colors.orange.shade300,
    '#F44336': Colors.red.shade300,
    '#9C27B0': Colors.purple.shade300,
  };

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _descriptionController.text = widget.note!.description;
      _selectedLabel = widget.note!.label;
      _selectedColor = widget.note!.color;
      _imagePath = widget.note!.imagePath;
    }
    _previousText = _descriptionController.text;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // ------------------------------------
  // Metode Penanganan Data dan UI
  // ------------------------------------

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);

      if (pickedFile != null) {
        setState(() {
          _imagePath = pickedFile.path;
        });
        _showSuccess('Gambar berhasil dipilih! 🖼️');
      }
    } catch (e) {
      _showError('Gagal memilih gambar. Pastikan izin telah diberikan.');
    }
  }

  void _removeImage() {
    setState(() {
      _imagePath = null;
    });
    _showSuccess('Gambar berhasil dihapus.');
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _saveNote() {
    if (_formKey.currentState!.validate()) {
      final result = {
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'label': _selectedLabel,
        'color': _selectedColor,
        'imagePath': _imagePath,
      };
      
      // Mengirim kembali Map<String, dynamic> yang berisi data catatan
      Navigator.of(context).pop(result);
    }
  }

  // ------------------------------------
  // Metode Formatting Teks
  // ------------------------------------

  void _addChecklistItem(bool checked) {
    final cursorPosition = _descriptionController.selection.baseOffset;
    final currentText = _descriptionController.text;
    
    // Memanggil fungsi dari TextFormatter
    final newText = TextFormatter.addChecklistItem(currentText, cursorPosition, checked: checked);

    _descriptionController.value = _descriptionController.value.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length), // Set kursor di akhir
    );
  }

  void _addNumberedItem() {
    final cursorPosition = _descriptionController.selection.baseOffset;
    final currentText = _descriptionController.text;
    
    // Memanggil fungsi dari TextFormatter
    final newText = TextFormatter.addNumberedItem(currentText, cursorPosition);

    _descriptionController.value = _descriptionController.value.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length), // Set kursor di akhir
    );
  }

  void _toggleChecklistItem() {
    final cursorPosition = _descriptionController.selection.baseOffset;
    final currentText = _descriptionController.text;

    // Memanggil fungsi dari TextFormatter
    final newText = TextFormatter.toggleChecklistAtCursor(currentText, cursorPosition);

    _descriptionController.value = _descriptionController.value.copyWith(
      text: newText,
      selection: TextSelection.fromPosition(TextPosition(offset: cursorPosition)), // Pertahankan posisi kursor
    );
  }

  void _handleTextChange(String newValue) {
    // Logic auto-continuation ketika user menekan Enter
    if (newValue.length > _previousText.length &&
        newValue.endsWith('\n')) {
      final cursorPosition = newValue.length;

      // Memanggil fungsi dari TextFormatter
      final result = TextFormatter.handleEnterPress(newValue, cursorPosition);

      if (result['shouldUpdate'] == true) {
        final newText = result['newText'] as String;
        final newCursorPos = result['newCursorPosition'] as int;

        _descriptionController.value = _descriptionController.value.copyWith(
          text: newText,
          selection: TextSelection.fromPosition(TextPosition(offset: newCursorPos)),
        );

        _previousText = newText;
        return;
      }
    }

    _previousText = newValue;
  }
  
  // ------------------------------------
  // Widget Pembantu Desain
  // ------------------------------------

  Widget _buildFormatButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: IconButton(
        icon: Icon(icon, size: 20, color: Colors.blueGrey.shade700),
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: Colors.blueGrey.shade50,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(8),
        ),
      ),
    );
  }
  
  Widget _buildColorDot(String hexColor) {
    return Container(
      width: 16,
      height: 16,
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        color: _colors[hexColor],
        shape: BoxShape.circle,
        border: Border.all(
          color: _selectedColor == hexColor ? Colors.black : Colors.transparent,
          width: 2,
        ),
      ),
    );
  }

  // ------------------------------------
  // Widget Build Utama
  // ------------------------------------

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.note != null;
    final selectedNoteColor = _colors[_selectedColor] ?? Colors.blue.shade300;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Catatan' : 'Buat Catatan Baru',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: selectedNoteColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveNote,
            tooltip: 'Simpan',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Warna Catatan di Background atas (Match AppBar)
                Container(
                  height: 2,
                  width: double.infinity,
                  color: selectedNoteColor.withOpacity(0.8),
                ),
                const SizedBox(height: 16),

                // Title Field (Desain minimalis tanpa border)
                TextFormField(
                  controller: _titleController,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  decoration: const InputDecoration(
                    hintText: 'Judul Catatan',
                    labelText: 'Judul',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Judul tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const Divider(height: 16),
                const SizedBox(height: 8),

                // Formatting Toolbar
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      _buildFormatButton(
                        icon: Icons.check_box_outline_blank,
                        tooltip: 'Checklist Kosong',
                        onPressed: () => _addChecklistItem(false),
                      ),
                      const SizedBox(width: 4),
                      _buildFormatButton(
                        icon: Icons.check_box,
                        tooltip: 'Checklist Tercentang',
                        onPressed: () => _addChecklistItem(true),
                      ),
                      const SizedBox(width: 4),
                      _buildFormatButton(
                        icon: Icons.format_list_numbered,
                        tooltip: 'Numbered List',
                        onPressed: _addNumberedItem,
                      ),
                      const SizedBox(width: 4),
                      _buildFormatButton(
                        icon: Icons.toggle_on,
                        tooltip: 'Toggle Checklist',
                        onPressed: _toggleChecklistItem,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                
                // Description TextFormField (Desain minimalis tanpa border)
                TextFormField(
                  controller: _descriptionController,
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  onChanged: _handleTextChange,
                  decoration: const InputDecoration(
                    hintText: 'Mulai menulis catatan Anda di sini...',
                    labelText: 'Deskripsi',
                    border: InputBorder.none,
                    alignLabelWithHint: true,
                    contentPadding: EdgeInsets.zero,
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Deskripsi tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                const Divider(height: 16),
                const SizedBox(height: 8),


                // Label & Color Selection in Row/Wrap
                Wrap(
                  spacing: 16.0,
                  runSpacing: 16.0,
                  children: [
                    // Label Selection
                    SizedBox(
                      width: 150,
                      child: DropdownButtonFormField<String>(
                        value: _selectedLabel,
                        decoration: InputDecoration(
                          labelText: 'Label',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          isDense: true,
                        ),
                        items: _labels.map((String label) {
                          return DropdownMenuItem<String>(
                            value: label,
                            child: Text(label, style: const TextStyle(fontSize: 14)),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedLabel = newValue!;
                          });
                        },
                      ),
                    ),
                    
                    // Color Selection
                    SizedBox(
                      width: 150,
                      child: DropdownButtonFormField<String>(
                        value: _selectedColor,
                        decoration: InputDecoration(
                          labelText: 'Warna',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          isDense: true,
                        ),
                        items: _colors.entries.map((entry) {
                          return DropdownMenuItem<String>(
                            value: entry.key,
                            child: Row(
                              children: [
                                _buildColorDot(entry.key),
                                Text(
                                  entry.key,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedColor = newValue!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Image Picker Section - Elevated Card
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Gambar Lampiran',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              icon: const Icon(Icons.photo_library, size: 20),
                              label: const Text('Pilih Gambar', style: TextStyle(fontSize: 14)),
                              onPressed: _pickImage,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: selectedNoteColor.withOpacity(0.8),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                            const SizedBox(width: 16),
                            if (_imagePath != null)
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Gambar dipilih! 🖼️',
                                      style: TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      _imagePath!.split('/').last,
                                      style: const TextStyle(
                                          fontSize: 12, color: Colors.grey),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        if (_imagePath != null)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              icon: const Icon(Icons.delete_forever, color: Colors.red),
                              label: const Text('Hapus Gambar',
                                  style: TextStyle(color: Colors.red, fontSize: 14)),
                              onPressed: _removeImage,
                            ),
                          ),
                        if (_imagePath != null)
                        const SizedBox(height: 8),
                        if (_imagePath != null)
                        Container(
                          constraints: const BoxConstraints(maxHeight: 150),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            // Menggunakan Image.file karena _imagePath adalah path file lokal
                            image: DecorationImage(
                              image: FileImage(File(_imagePath!)), 
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: null, 
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Save Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saveNote,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: selectedNoteColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                    ),
                    child: Text(
                      isEditing ? 'UPDATE CATATAN' : 'SIMPAN CATATAN',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}