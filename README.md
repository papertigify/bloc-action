# Bloc Action

A Flutter package that extends [flutter_bloc](https://pub.dev/packages/flutter_bloc) to support one-time side effects called "actions". Actions are perfect for triggering UI side effects like showing snackbars or performing navigation - things that should happen once.

## Features

✅ **One-time side effects**: Emit actions that are consumed once, unlike states that persist  
✅ **Observability**: Built-in action monitoring via `BlocActionObserver`  
✅ **Flutter integration**: `BlocActionListener` widget for reacting to actions in the UI  
✅ **flutter_bloc compatibility**: Works seamlessly with existing flutter_bloc widgets and patterns  

## Usage

### 1. Define a contract

```dart
sealed class CounterAction {}

final class ShowSnackBar extends CounterAction {}
```

### 2. Create a BlocAction

Instead of extending `Bloc`, extend `BlocAction`:

```dart
class CounterBloc extends BlocAction<CounterEvent, int, CounterAction> {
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
```

### 3. Listen to Actions in the UI

Use `BlocActionListener` to react to actions:

```dart
class CounterPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocActionListener<CounterBloc, CounterAction>(
      actionListener: (context, action) {
        switch (action) {
          case ShowSnackBar():
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Congrats!')));
        }
      },
      child: BlocBuilder<CounterBloc, int>(
        builder: (context, count) {
          return Scaffold(
            appBar: AppBar(title: const Text('Counter')),
            body: Center(child: Text('$count')),
            floatingActionButton: FloatingActionButton(
              onPressed: () => context.read<CounterBloc>().add(CounterIncrementPressed()),
              child: const Icon(Icons.add),
            ),
          );
        },
      ),
    );
  }
}
```

### 4. Set up Action Observability (Optional)

Monitor all actions across your app with `BlocActionObserver`:

```dart
// BlocActionObserver extends BlocObserver, providing all standard observer functionality
// plus action monitoring capabilities
class MyBlocObserver extends BlocActionObserver {
  @override
  void onAction(Bloc<dynamic, dynamic> bloc, Object? action) {
    super.onAction(bloc, action);
    debugPrint('Action: $action from ${bloc.runtimeType}');
  }
}

void main() {
  Bloc.observer = MyBlocObserver();
  runApp(MyApp());
}
```

### 5. Using with `MultiBlocListener`

You can use both `BlocListener` for state changes and `BlocActionListener` for actions:

```dart
MultiBlocListener(
  listeners: [
    BlocListener<TodoBloc, TodoState>(
      listener: (context, state) {
        // React to state changes
        if (state.isLoading) {
          showLoadingIndicator(context);
        } else {
          hideLoadingIndicator(context);
        }
      },
    ),
    BlocActionListener<TodoBloc, TodoAction>(
      actionListener: (context, action) {
        // React to one-time actions
        switch (action) {
          case ShowUndoSnackBar():
            // Show undo snackbar
          case NavigateToDetail():
            // Handle navigation
        }
      },
    ),
  ],
  child: // Your UI
)
```

## When to Use Actions vs States

**Use States for:**
- Data that the UI displays
- Any information that might be needed across rebuilds

**Use Actions for:**
- Navigation
- Showing snackbars/toasts
- Any one-time side effect

## Additional Information

This package is designed to work seamlessly with the existing flutter_bloc ecosystem. All standard flutter_bloc widgets (`BlocProvider`, `BlocBuilder`, `BlocConsumer`, etc.) work normally with `BlocAction`.
