import 'package:flutter_test/flutter_test.dart';
import 'package:app4_notes_tasks/main.dart';

void main() {
  test('Note converts to JSON and back correctly', () {
    final note = Note(
      id: '1',
      title: 'Study Flutter',
      body: 'Complete the holiday assignment',
      createdAt: DateTime(2026, 12, 31),
      isTask: true,
      completed: true,
      pinned: true,
    );

    final restored = Note.fromJson(note.toJson());

    expect(restored.id, note.id);
    expect(restored.title, note.title);
    expect(restored.body, note.body);
    expect(restored.createdAt, note.createdAt);
    expect(restored.isTask, true);
    expect(restored.completed, true);
    expect(restored.pinned, true);
  });

  test('New notes are incomplete and unpinned by default', () {
    final note = Note(
      id: '2',
      title: 'New Note',
      body: 'Example description',
      createdAt: DateTime.now(),
    );

    expect(note.completed, false);
    expect(note.pinned, false);
    expect(note.isTask, false);
  });
}
