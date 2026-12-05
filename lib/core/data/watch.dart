import 'dart:async';

import 'package:drift/drift.dart';

/// Emits [load]'s result now and again whenever one of [tables] changes.
Stream<T> watchTables<T>(GeneratedDatabase db, Future<T> Function() load, Set<ResultSetImplementation> tables) {
  late StreamController<T> controller;
  StreamSubscription<void>? sub;
  var dirty = false;
  var loading = false;

  Future<void> run() async {
    if (loading) {
      dirty = true;
      return;
    }
    loading = true;
    try {
      do {
        dirty = false;
        final v = await load();
        if (!controller.isClosed) controller.add(v);
      } while (dirty && !controller.isClosed);
    } catch (e, s) {
      if (!controller.isClosed) controller.addError(e, s);
    } finally {
      loading = false;
    }
  }

  controller = StreamController<T>(
    onListen: () {
      run();
      sub = db
          .tableUpdates(TableUpdateQuery.onAllTables(tables))
          .listen((_) => run());
    },
    onCancel: () => sub?.cancel(),
  );
  return controller.stream;
}

