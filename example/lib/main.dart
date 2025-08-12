import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_action/bloc_action.dart';

// Events
sealed class CounterEvent {}

final class CounterIncrementPressed extends CounterEvent {}

// Actions
sealed class CounterAction {}

final class ShowSnackBar extends CounterAction {}

// Bloc with BlocAction
final class CounterBloc extends Bloc<CounterEvent, int> with BlocAction<int, CounterAction> {
  CounterBloc() : super(0) {
    on<CounterIncrementPressed>(_onIncrement);
  }

  void _onIncrement(CounterIncrementPressed event, Emitter<int> emit) {
    emit(state + 1);

    // Emit an action for one-time side effects
    if (state == 10) {
      action(ShowSnackBar());
    }
  }
}

// Observer for monitoring actions
class MyBlocObserver extends BlocActionObserver {
  @override
  void onAction(BlocBase<dynamic> bloc, Object? action) {
    super.onAction(bloc, action);
    debugPrint('Action: $action from ${bloc.runtimeType}');
  }
}

// UI
class CounterPage extends StatelessWidget {
  const CounterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocActionListener<CounterBloc, CounterAction>(
      actionListener: (context, action) {
        switch (action) {
          case ShowSnackBar():
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Congrats!')));
        }
      },
      child: BlocBuilder<CounterBloc, int>(
        builder: (context, count) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Bloc Action Example'),
              backgroundColor: Theme.of(context).colorScheme.inversePrimary,
            ),
            body: Center(child: Text('$count', style: Theme.of(context).textTheme.headlineMedium)),
            floatingActionButton: FloatingActionButton(
              onPressed: () => context.read<CounterBloc>().add(CounterIncrementPressed()),
              tooltip: 'Increment',
              child: const Icon(Icons.add),
            ),
          );
        },
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bloc Action Example',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple), useMaterial3: true),
      home: BlocProvider(create: (context) => CounterBloc(), child: const CounterPage()),
    );
  }
}

void main() {
  // Set up action observability
  Bloc.observer = MyBlocObserver();
  runApp(const MyApp());
}
