import 'package:meta/meta.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class BlocActionObserver extends BlocObserver {
  const BlocActionObserver();

  /// Called whenever an [action] is `emitted` from any [bloc] with the given [bloc]
  /// and [action].
  /// [onAction] is called before the [action] is emitted.
  @protected
  @mustCallSuper
  void onAction(Bloc<dynamic, dynamic> bloc, Object? action) {}
}
