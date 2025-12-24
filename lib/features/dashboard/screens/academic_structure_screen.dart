// lib/features/dashboard/screens/academic_structure_screen.dart
import 'package:flutter/material.dart';
import '../../../services/academic_service.dart';
import 'stream_allocation_screen.dart'; // <--- 1. ADDED IMPORT

class AcademicStructureScreen extends StatefulWidget {
  final String schoolId;
  const AcademicStructureScreen({super.key, required this.schoolId});

  @override
  State<AcademicStructureScreen> createState() => _AcademicStructureScreenState();
}

class _AcademicStructureScreenState extends State<AcademicStructureScreen> {
  final AcademicService _service = AcademicService();
  List<Map<String, dynamic>> _classes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  Future<void> _loadClasses() async {
    final classes = await _service.getClasses(widget.schoolId);
    if (!mounted) return;
    setState(() {
      _classes = classes;
      _isLoading = false;
    });
  }

  void _showAddClassDialog() {
    final nameCtrl = TextEditingController();
    final levelCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add New Class"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Class Name (e.g. Senior 1)")),
            const SizedBox(height: 10),
            TextField(controller: levelCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Level Index (e.g. 1 for S1)")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isEmpty) return;
              await _service.createClass(widget.schoolId, nameCtrl.text, int.tryParse(levelCtrl.text) ?? 0);
              if (mounted) {
                Navigator.pop(context);
                _loadClasses();
              }
            }, 
            child: const Text("Create")
          ),
        ],
      ),
    );
  }

  void _showStreamsModal(String classId, String className) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => StreamManagerSheet(
        classId: classId, 
        className: className, 
        service: _service,
        schoolId: widget.schoolId, // <--- 2. PASSED SCHOOL ID
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Academic Structure", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ElevatedButton.icon(
                  onPressed: _showAddClassDialog, 
                  icon: const Icon(Icons.add), 
                  label: const Text("Add Class")
                )
              ],
            ),
            const SizedBox(height: 20),
            _isLoading 
              ? const Center(child: CircularProgressIndicator())
              : Expanded(
                  child: ListView.builder(
                    itemCount: _classes.length,
                    itemBuilder: (context, index) {
                      final cls = _classes[index];
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue[100],
                            child: Text("${cls['level_index']}"),
                          ),
                          title: Text(cls['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: const Text("Tap to manage streams"),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () => _showStreamsModal(cls['id'], cls['name']),
                        ),
                      );
                    },
                  ),
                )
          ],
        ),
      ),
    );
  }
}

// --- Sub-Widget for managing streams inside a class ---
class StreamManagerSheet extends StatefulWidget {
  final String classId;
  final String className;
  final AcademicService service;
  final String schoolId; // <--- 3. ADDED VARIABLE

  const StreamManagerSheet({
    super.key, 
    required this.classId, 
    required this.className, 
    required this.service,
    required this.schoolId, // <--- 3. ADDED TO CONSTRUCTOR
  });

  @override
  State<StreamManagerSheet> createState() => _StreamManagerSheetState();
}

class _StreamManagerSheetState extends State<StreamManagerSheet> {
  List<Map<String, dynamic>> _streams = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStreams();
  }

  Future<void> _loadStreams() async {
    final data = await widget.service.getStreams(widget.classId);
    if(mounted) setState(() { _streams = data; _loading = false; });
  }

  void _addStream() {
    final nameCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Add Stream to ${widget.className}"),
        content: TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Stream Name (e.g. Blue)")),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              await widget.service.createStream(widget.classId, nameCtrl.text);
              if(mounted) {
                Navigator.pop(context);
                _loadStreams();
              }
            }, 
            child: const Text("Add")
          )
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("${widget.className} Streams", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(onPressed: _addStream, icon: const Icon(Icons.add_circle, color: Colors.blue, size: 30))
            ],
          ),
          const Divider(),
          _loading 
            ? const LinearProgressIndicator()
            : Expanded(
                child: _streams.isEmpty 
                  ? const Center(child: Text("No streams added yet."))
                  : ListView.builder(
                      itemCount: _streams.length,
                      itemBuilder: (_, i) => ListTile(
                        leading: const Icon(Icons.subdirectory_arrow_right),
                        title: Text(_streams[i]['name']),
                        subtitle: const Text("Tap to assign teachers"), // <--- Hint
                        trailing: const Icon(Icons.arrow_forward, size: 16),
                        onTap: () {
                          // <--- 4. ADDED NAVIGATION LOGIC
                          Navigator.push(context, MaterialPageRoute(builder: (_) => 
                            StreamAllocationScreen(
                              schoolId: widget.schoolId, 
                              streamId: _streams[i]['id'],
                              streamName: _streams[i]['name'],
                              className: widget.className,
                            )
                          ));
                        },
                      ),
                    ),
              )
        ],
      ),
    );
  }
}