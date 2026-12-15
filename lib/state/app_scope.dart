// ignore: dangling_library_doc_comments
import 'package:material_ui/material_ui.dart';
import 'package:study_tracking_app/state/app_state.dart';

/// Makes [AppState] available anywhere below it.
// ignore: dangling_library_doc_comments
///
// ignore: dangling_library_doc_comments
/// `AppScope.of(context)` rebuilds the caller when the state changes;
// ignore: dangling_library_doc_comments
/// `AppScope.read(context)` does not (use it inside callbacks).

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found above this context.');
    return scope!.notifier!;
  }

  static AppState read(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found above this context.');
    return scope!.notifier!;
  }
}
