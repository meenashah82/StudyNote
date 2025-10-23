import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

void main() => runApp(const FilePickerTestApp());

class FilePickerTestApp extends StatelessWidget {
  const FilePickerTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'File Picker Test',
      debugShowCheckedModeBanner: false,
      home: FilePickerTestPage(),
    );
  }
}

class FilePickerTestPage extends StatefulWidget {
  const FilePickerTestPage({super.key});

  @override
  State<FilePickerTestPage> createState() => _FilePickerTestPageState();
}

class _FilePickerTestPageState extends State<FilePickerTestPage> {
  String? _pickedFileName;

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'txt'],
      );

      setState(() {
        _pickedFileName = result?.files.first.name ?? 'No file selected';
      });
    } catch (e) {
      setState(() {
        _pickedFileName = 'Error picking file: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('File Picker Test')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: _pickFile,
              child: const Text('Pick a File (PDF/TXT)'),
            ),
            const SizedBox(height: 20),
            Text(
              _pickedFileName ?? 'No file picked yet',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}