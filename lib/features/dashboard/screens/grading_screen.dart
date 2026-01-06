// lib/features/dashboard/screens/grading_screen.dart
import 'package:flutter/material.dart';
import '../../../services/grading_service.dart';

class GradingScreen extends StatefulWidget {
  final String streamId;
  final String subjectId;
  final String className;
  final String subjectName;

  const GradingScreen({
    super.key,
    required this.streamId,
    required this.subjectId,
    required this.className,
    required this.subjectName,
  });

  @override
  State<GradingScreen> createState() => _GradingScreenState();
}

class _GradingScreenState extends State<GradingScreen> {
  final GradingService _service = GradingService();
  List<Map<String, dynamic>> _students = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await _service.getGradebook(widget.streamId, widget.subjectId);
    if(mounted) setState(() { _students = data; _isLoading = false; });
  }

  void _saveMark(String studentId, String value) async {
    final int? score = int.tryParse(value);
    if (score == null || score < 0 || score > 100) return; // Basic validation

    await _service.saveMark(
      studentId: studentId,
      subjectId: widget.subjectId,
      score: score,
    );
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Mark saved"), duration: Duration(milliseconds: 500)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.subjectName} - ${widget.className}"),
        backgroundColor: Colors.teal[800],
        foregroundColor: Colors.white,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                color: Colors.grey[200],
                child: const Row(
                  children: [
                    Expanded(flex: 2, child: Text("Student Name", style: TextStyle(fontWeight: FontWeight.bold))),
                    Expanded(flex: 1, child: Text("Score (%)", style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  itemCount: _students.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (ctx, i) {
                    final student = _students[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(student['name'], style: const TextStyle(fontSize: 16)),
                          ),
                          Expanded(
                            flex: 1,
                            child: TextFormField(
                              initialValue: student['score']?.toString() ?? '',
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                                hintText: "-",
                              ),
                              onFieldSubmitted: (val) => _saveMark(student['student_id'], val),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
    );
  }
}