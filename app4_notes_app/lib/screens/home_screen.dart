import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../services/note_storage.dart';
import 'note_editor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = NoteStorage();
  List<Note> _notes = [];
  String _query = '';
  bool _loading = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final notes = await _storage.load();
      if (!mounted) return;
      setState(() {
        _notes = notes;
        _loading = false;
      });
    } catch (_) {
      // Do not allow editing, so unreadable data is not overwritten.
      if (!mounted) return;
      setState(() {
        _loadFailed = true;
        _loading = false;
      });
    }
  }

  /// Search matches, with pinned notes first and then the newest.
  List<Note> get _visible {
    final query = _query.trim().toLowerCase();
    final matches = _notes
        .where((n) =>
            n.title.toLowerCase().contains(query) ||
            n.body.toLowerCase().contains(query))
        .toList();
    matches.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.timestamp.compareTo(a.timestamp);
    });
    return matches;
  }

  /// Updates the screen, then writes the change to local storage.
  Future<void> _update(VoidCallback change) async {
    setState(change);
    try {
      await _storage.save(_notes);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save your changes.')),
      );
    }
  }

  void _replace(Note updated) {
    _update(() {
      final index = _notes.indexWhere((n) => n.id == updated.id);
      if (index == -1) {
        _notes.add(updated);
      } else {
        _notes[index] = updated;
      }
    });
  }

  Future<void> _openEditor([Note? note]) async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (_) => NoteEditorScreen(note: note)),
    );
    if (result != null && mounted) _replace(result);
  }

  Future<void> _confirmDelete(Note note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete note?'),
        content: Text('"${note.title}" will be removed permanently.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      _update(() => _notes.removeWhere((n) => n.id == note.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ready = !_loading && !_loadFailed;

    return Scaffold(
      appBar: AppBar(title: const Text('Notes & Tasks')),
      floatingActionButton: ready
          ? FloatingActionButton(
              onPressed: () => _openEditor(),
              tooltip: 'New note',
              child: const Icon(Icons.add),
            )
          : null,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadFailed) {
      return const Center(child: Text('Could not read your saved notes.'));
    }

    final visible = _visible;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search title or content',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? const Center(child: Text('No notes found.'))
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: visible.length,
                  itemBuilder: (context, index) => _buildCard(visible[index]),
                ),
        ),
      ],
    );
  }

  Widget _buildCard(Note note) {
    final time = note.timestamp;
    final stamp = '${time.day}/${time.month}/${time.year} '
        '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';

    return Card(
      key: ValueKey(note.id),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        onTap: () => _openEditor(note),
        leading: Checkbox(
          value: note.isDone,
          onChanged: (value) => _replace(note.copyWith(isDone: value)),
        ),
        title: Text(
          note.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            decoration: note.isDone ? TextDecoration.lineThrough : null,
          ),
        ),
             subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (note.body.isNotEmpty)
              Text(note.body, maxLines: 2, overflow: TextOverflow.ellipsis),
            Text(stamp),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: note.isPinned ? 'Unpin' : 'Pin',
              icon: Icon(
                note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
              ),
              onPressed: () =>
                  _replace(note.copyWith(isPinned: !note.isPinned)),
            ),
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmDelete(note),
            ),
          ],
        ),
      ),
    );
  }
}
