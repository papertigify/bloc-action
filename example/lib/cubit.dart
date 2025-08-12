import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_action/bloc_action.dart';

// Actions
sealed class CounterAction {}

final class ShowSnackBar extends CounterAction {}

// Cubit with BlocAction
final class CounterCubit extends Cubit<int> with BlocAction<int, CounterAction> {
  CounterCubit() : super(0);

  void increment() {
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
    return BlocActionListener<CounterCubit, CounterAction>(
      actionListener: (context, action) {
        switch (action) {
          case ShowSnackBar():
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Congrats!')));
        }
      },
      child: BlocBuilder<CounterCubit, int>(
        builder: (context, count) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Bloc Action Example'),
              backgroundColor: Theme.of(context).colorScheme.inversePrimary,
            ),
            body: Center(child: Text('$count', style: Theme.of(context).textTheme.headlineMedium)),
            floatingActionButton: FloatingActionButton(
              onPressed: () => context.read<CounterCubit>().increment(),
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
      home: BlocProvider(create: (context) => CounterCubit(), child: const CounterPage()),
    );
  }
}

void main() {
  // Set up action observability
  Bloc.observer = MyBlocObserver();
  runApp(const MyApp());
}
