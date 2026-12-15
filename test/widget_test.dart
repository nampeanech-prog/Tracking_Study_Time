
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_tracking_app/models/task.dart';
import 'package:study_tracking_app/state/app_state.dart';
import 'package:study_tracking_app/utils/dates.dart';

Task _task(String title, {DateTime? due}) => Task(
      id: Task.newId(),
      title: title,
      dueAt: due ?? DateTime.now().add(const Duration(hours: 2)),
    );

Future<AppState> _newState() async {
  SharedPreferences.setMockInitialValues({});
  return AppState.load();
}

Future<void> _signUp(AppState state) async {
  final error = await state.signUp(
    email: 'sam@example.com',
    username: 'sam_01',
    password: 'correct-horse',
  );
  expect(error, isNull);
}

void main() {
  group('Task', () {
    test('survives a JSON round trip', () {
      final original = Task(
        id: 'a1',
        title: 'Read chapter 3',
        notes: 'Pages 40-60',
        subject: 'English',
        dueAt: DateTime(2026, 12, 8, 10, 30),
        priority: Priority.high,
        done: true,
        durationMinutes: 45,
        focusMinutes: 20,
        completedAt: DateTime(2026, 12, 7, 9),
      );
      final copy = Task.fromJson(original.toJson());
      expect(copy.id, 'a1');
      expect(copy.title, 'Read chapter 3');
      expect(copy.notes, 'Pages 40-60');
      expect(copy.subject, 'English');
      expect(copy.dueAt, original.dueAt);
      expect(copy.priority, Priority.high);
      expect(copy.done, isTrue);
      expect(copy.durationMinutes, 45);
      expect(copy.focusMinutes, 20);
      expect(copy.completedAt, original.completedAt);
    });

    test('copyWith can clear completedAt', () {
      final done = _task('x').copyWith(done: true, completedAt: DateTime.now());
      final undone = done.copyWith(done: false, clearCompletedAt: true);
      expect(undone.completedAt, isNull);
    });
  });

  group('dates', () {
    test('formatDay names nearby days', () {
      final now = DateTime(2026, 12, 7, 12);
      expect(formatDay(DateTime(2026, 12, 7, 18), now: now), 'Today');
      expect(formatDay(DateTime(2026, 12, 8, 9), now: now), 'Tomorrow');
      expect(formatDay(DateTime(2026, 12, 6, 9), now: now), 'Yesterday');
      expect(formatDay(DateTime(2026, 12, 20, 9), now: now), 'Sun, 20 Dec');
    });

    test('formatTime uses a 12 hour clock', () {
      expect(formatTime(DateTime(2026, 1, 1, 0, 5)), '12:05 AM');
      expect(formatTime(DateTime(2026, 1, 1, 11, 0)), '11:00 AM');
      expect(formatTime(DateTime(2026, 1, 1, 12, 0)), '12:00 PM');
      expect(formatTime(DateTime(2026, 1, 1, 17, 45)), '5:45 PM');
    });

    test('formatDuration', () {
      expect(formatDuration(45), '45m');
      expect(formatDuration(120), '2h');
      expect(formatDuration(90), '1h 30m');
    });
  });

  group('AppState accounts', () {
    test('sign up creates sample tasks and signs in', () async {
      final state = await _newState();
      await _signUp(state);
      expect(state.isSignedIn, isTrue);
      expect(state.user.username, 'sam_01');
      expect(state.tasks.length, 3);
    });

    test('rejects a taken username and a wrong password', () async {
      final state = await _newState();
      await _signUp(state);
      await state.signOut();
      expect(state.isSignedIn, isFalse);

      final taken = await state.signUp(
        email: 'other@example.com',
        username: 'SAM_01',
        password: 'whatever-123',
      );
      expect(taken, isNotNull);

      final wrong = await state.signIn(identifier: 'sam_01', password: 'nope');
      expect(wrong, isNotNull);
      expect(state.isSignedIn, isFalse);
    });

    test('signs in with username or email', () async {
      final state = await _newState();
      await _signUp(state);
      await state.signOut();

      expect(
        await state.signIn(identifier: 'sam@example.com', password: 'correct-horse'),
        isNull,
      );
      expect(state.isSignedIn, isTrue);
    });

    test('tasks and session are restored after a restart', () async {
      final state = await _newState();
      await _signUp(state);
      state.addTask(_task('Persist me'));
      // Let the un-awaited save finish.
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final reloaded = await AppState.load();
      expect(reloaded.isSignedIn, isTrue);
      expect(reloaded.tasks.any((t) => t.title == 'Persist me'), isTrue);
    });
  });

  group('AppState tasks', () {
    test('toggle, delete and restore', () async {
      final state = await _newState();
      await _signUp(state);
      final task = state.tasks.first;

      state.toggleDone(task.id);
      expect(state.tasks.firstWhere((t) => t.id == task.id).done, isTrue);
      expect(state.completedToday, 1);

      final index = state.deleteTask(task.id);
      expect(state.tasks.any((t) => t.id == task.id), isFalse);

      state.restoreTask(task, index);
      expect(state.tasks.any((t) => t.id == task.id), isTrue);
    });

    test('streak counts consecutive days with a finished task', () async {
      final state = await _newState();
      await _signUp(state);
      expect(state.streak, 0);

      final now = DateTime.now();
      for (var daysAgo = 0; daysAgo < 3; daysAgo++) {
        state.addTask(_task('d$daysAgo').copyWith(
          done: true,
          completedAt: DateTime(now.year, now.month, now.day - daysAgo, 12),
        ));
      }
      expect(state.streak, 3);
      expect(state.weeklyDone.last, 1);
      expect(state.weeklyDone.length, 7);
    });

    test('focus minutes are added to the task and the week', () async {
      final state = await _newState();
      await _signUp(state);
      final task = state.tasks.first;

      state.logFocus(taskId: task.id, minutes: 25);
      expect(state.tasks.firstWhere((t) => t.id == task.id).focusMinutes, 25);
      expect(state.focusMinutesThisWeek, 25);
      expect(state.focusMinutesTotal, 25);
    });
  });
}
