// lib/screens/ai_assistant_screen.dart
// Ask Gemini one question and show the answer (PDF Part A item 4).
import 'package:flutter/material.dart';
import '../services/ai_service.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});
  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final _ai = AiService();
  final _controller = TextEditingController();
  String? _question;
  String? _answer;
  bool _loading = false;

  Future<void> _ask() async {
    final q = _controller.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _loading = true;
      _question = q;
      _answer = null;
    });
    final a = await _ai.ask(q);
    if (!mounted) return;
    setState(() {
      _answer = a;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ask the AI assistant')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'e.g. Which hotel is best for a family of 4?',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: 'Ask',
                  icon: const Icon(Icons.send),
                  onPressed: _loading ? null : _ask,
                ),
              ),
              onSubmitted: (_) => _ask(),
            ),
            const SizedBox(height: 16),
            if (_loading) const LinearProgressIndicator(),
            Expanded(
              child: ListView(
                children: [
                  if (_question != null)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.person),
                        title: Text(_question!),
                      ),
                    ),
                  if (_answer != null)
                    Card(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      child: ListTile(
                        leading: const Icon(Icons.auto_awesome),
                        title: Text(_answer!),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
