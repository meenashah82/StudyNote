import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdf_render/pdf_render_widgets.dart';
import 'package:pdf_render/pdf_render.dart';


// Notebook class and constructor 
class Notebook {
  String name;
  Color color;
  List<PlatformFile> files = [];

  Notebook({required this.name, required this.color});
}

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Virtual Notebook', // App title
      debugShowCheckedModeBanner: false, 
      theme: ThemeData(
        primarySwatch: Colors.grey,
        fontFamily: 'Georgia',
      ),
      home: const HomeScreen(), //Main screen
    );
  }
}


// Page view for a notebook
class NotebookPage extends StatefulWidget {
  final Notebook notebook;
  final VoidCallback onUpdate;
  final VoidCallback onDelete;

  const NotebookPage({
    super.key,
    required this.notebook,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<NotebookPage> createState() => _NotebookPageState();
}

class _NotebookPageState extends State<NotebookPage> {
  late String notebookName;
  late Color notebookColor;
  int currentPage = 0; // 0 = cover, >0 = file index
  PdfDocument? _currentPdf;

  @override
  void initState() {
    super.initState();
    notebookName = widget.notebook.name;
    notebookColor = widget.notebook.color;
  }
   // Pick a PDF or TXT file
  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any, // less restrictive
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final picked = result.files.first;
        setState(() {
          widget.notebook.files.add(picked);
          currentPage = widget.notebook.files.length; // jump to new page
        });

        await _loadCurrentPdf(); // dynamically load PDF if needed
        widget.onUpdate();
      }
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking file: $e')),
      );
    }
  }

  // Load PDF for current page
  Future<void> _loadCurrentPdf() async {
    if (currentPage == 0) return;
    final file = widget.notebook.files[currentPage - 1];
    if (file.extension == 'pdf' && file.path != null) {
      _currentPdf?.dispose();
      _currentPdf = await PdfDocument.openFile(file.path!);
      setState(() {}); // refresh page
    }
  }

  // Read text file content
  Future<String> _readTxtFile(PlatformFile file) async {
    if (file.path == null) return "No content";
    try {
      return await File(file.path!).readAsString();
    } catch (e) {
      return "Error reading file";
    }
  }

  // Build content for the current page
  Widget _buildPageContent() {
    if (currentPage == 0) {
  // Cover page
  return Container(
    decoration: BoxDecoration(
      color: notebookColor,
      borderRadius: const BorderRadius.all(Radius.circular(7)),
      boxShadow: const [
        BoxShadow(
          color: Colors.black26,
          blurRadius: 10,
          offset: Offset(5, 5),
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.only(left: 15),
      child: Center(
        child: Text(
          notebookName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    ),
  );
}
 else {
      final file = widget.notebook.files[currentPage - 1];

      if (file.extension == 'pdf') {
        if (_currentPdf != null) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(7)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  offset: Offset(5, 5),
                ),
              ],
            ),
            child: PdfPageView(
              pdfDocument: _currentPdf!,
              pageNumber: 1, // first page
            ),
          );
        }
        return const Center(child: CircularProgressIndicator());
      } else {
        return FutureBuilder<String>(
          future: _readTxtFile(file),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(7)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(5, 5),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Text(
                  snapshot.data ?? "Empty file",
                  style: const TextStyle(fontSize: 18, color: Colors.black),
                ),
              ),
            );
          },
        );
      }
    }
  }

  // Color selection option
  Widget _colorOption(BuildContext context, Color color) {
    return GestureDetector(
      onTap: () {
        setState(() {
          notebookColor = color;
          widget.notebook.color = color;
        });
        widget.onUpdate();
        Navigator.pop(context);
      },
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _currentPdf?.dispose();
    super.dispose();
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: Colors.white,
      iconTheme: const IconThemeData(color: Color(0xFF8F8E8E)), // back button color
      elevation: 0,
    ),
      body: Align(
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // arrows, page navigation
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Left arrow
                IconButton(
                  icon: const Icon(Icons.arrow_left, size: 60, color: Colors.grey),
                  onPressed: currentPage > 0
                      ? () async {
                          setState(() => currentPage--);
                          await _loadCurrentPdf();
                        }
                      : null,
                ),

                SizedBox(
                  width: 212.5,
                  height: 275,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Container(
                          padding: const EdgeInsets.only(left: 15),
                          decoration: BoxDecoration(
                            color: currentPage == 0 ? notebookColor : Colors.white,
                            borderRadius: BorderRadius.circular(7),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 10,
                                offset: Offset(5, 5),
                              ),
                            ],
                          ),
                          child: _buildPageContent(),
                        ),
                      ),
                      if (currentPage == 0)
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          child: Container(
                            width: 30,
                            decoration: const BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(7),
                                bottomLeft: Radius.circular(7),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Right arrow
                IconButton(
                  icon: const Icon(Icons.arrow_right, size: 60, color: Colors.grey),
                  onPressed: currentPage < widget.notebook.files.length
                      ? () async {
                          setState(() => currentPage++);
                          await _loadCurrentPdf();
                        }
                      : null,
                ),
              ],
            ),

            const SizedBox(height: 40),

            // Bottom buttons (edit, add, delete)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                PopupMenuButton<String>(
                  icon: const Icon(Icons.edit, color: Color(0xFF8F8E8E), size: 55),
                  onSelected: (value) {
                    if (value == 'title') {
                      final controller = TextEditingController(text: notebookName);
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text("Edit Title"),
                          content: TextField(controller: controller),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Cancel"),
                            ),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  notebookName = controller.text;
                                  widget.notebook.name = notebookName;
                                });
                                widget.onUpdate();
                                Navigator.pop(context);
                              },
                              child: const Text("Save"),
                            ),
                          ],
                        ),
                      );
                    } else if (value == 'color') {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text("Edit Color"),
                          content: Wrap(
                            spacing: 4,
                            children: [
                              _colorOption(context, const Color(0xFFF7629B)),
                              _colorOption(context, const Color(0xFFF0435F)),
                              _colorOption(context, const Color(0xFFFF8F4E)),
                              _colorOption(context, const Color(0xFF88926C)),
                              _colorOption(context, const Color(0xFF495DCF)),
                              _colorOption(context, const Color(0xFF51A0C5)),
                              _colorOption(context, const Color(0xFF8378C2)),
                              _colorOption(context, const Color(0xFF74537C)),
                            ],
                          ),
                        ),
                      );
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'title', child: Text("Edit Title")),
                    PopupMenuItem(value: 'color', child: Text("Edit Color")),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Color(0xFF8F8E8E), size: 50),
                  onPressed: _pickFile,
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Color(0xFF8F8E8E), size: 55),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text("Delete Notebook"),
                        content: const Text("Are you sure you want to delete this notebook?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text("Cancel"),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              Navigator.pop(context);
                              widget.onDelete();
                            },
                            child: const Text("Delete", style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

//Notebook grid view
class _HomeScreenState extends State<HomeScreen> {
  final List<Notebook> notebooks = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.white,
        toolbarHeight: 160,
        elevation: 0,
        title: const Padding(
          padding: EdgeInsets.only(top: 50),
          child: Text(
            'my notes',
            style: TextStyle(
              fontFamily: 'Noteworthy',
              fontSize: 50,
              fontWeight: FontWeight.w300,
              color: Colors.black,
            ),
          ),
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 30,
          mainAxisSpacing: 30,
          childAspectRatio: 8.5 / 11,
        ),
        itemCount: notebooks.length,
        itemBuilder: (context, index) {
          final notebook = notebooks[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => NotebookPage(
                    notebook: notebook,
                    onUpdate: () => setState(() {}),
                    onDelete: () => setState(() => notebooks.removeAt(index)),
                  ),
                ),
              );
            },
            child: Row(
              children: [
                Container(
                  width: 20,
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(7),
                      bottomLeft: Radius.circular(7),
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: notebook.color,
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(7),
                        bottomRight: Radius.circular(7),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        notebook.name,
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 24,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            notebooks.add(
              Notebook(
                name: "Notebook ${notebooks.length + 1}",
                color: const Color(0xFF8F8E8E),
              ),
            );
          });
        },
        backgroundColor: const Color(0xFF8F8E8E),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
