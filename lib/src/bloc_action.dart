import 'dart:async';

import 'package:bloc_action/src/bloc_action_observer.dart';
import 'package:meta/meta.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// An object that provides access to a stream of actions over time.
abstract interface class ActionStreamable<Action> {
  Stream<Action> get actionStream;
}

/// An object that can emit new actions.
abstract interface class ActionEmittable<Action> {
  void action(Action action);
}

/// An object that combines [ActionStreamable] and [ActionEmittable] capabilities.
abstract interface class EmittableStreamableActionSource<Action>
    implements ActionStreamable<Action>, ActionEmittable<Action> {}

abstract base class BlocAction<Event, State, Action> extends Bloc<Event, State>
    implements EmittableStreamableActionSource<Action> {
  BlocAction(super.initialState);

  final _actionController = StreamController<Action>.broadcast();

  @override
  Stream<Action> get actionStream => _actionController.stream;

  @protected
  @override
  void action(Action action) {
    if (_actionController.isClosed) {
      throw StateError('Cannot emit new actions after calling close');
    }

    onAction(action);

    _actionController.add(action);
  }

  /// Called whenever an [action] is added to the Bloc.
  /// [onAction] is called before the [action] is emitted.
  ///
  /// **Note: `super.onAction` should always be called first.**
  /// ```dart
  /// @override
  /// void onAction(Action action) {
  ///   super.onAction(action);
  ///   // ...
  /// }
  /// ```
  @protected
  @mustCallSuper
  void onAction(Action action) {
    if (Bloc.observer case BlocActionObserver observer) {
      // ignore: invalid_use_of_protected_member
      observer.onAction(this, action);
    }
  }

  @override
  Future<void> close() async {
    await _actionController.close();
    return super.close();
  }
}
