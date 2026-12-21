import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_demo/controller/people_provider.dart';
import 'package:riverpod_demo/screen/add_person_screen.dart';
import 'package:riverpod_demo/screen/person_detail_screen.dart';

class PeopleScreen extends ConsumerWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final peopleAsync = ref.watch(peopleProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('People Directory')),
      body: peopleAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Something went wrong:\n$error',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => ref.invalidate(peopleProvider),
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
        data: (people) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(peopleProvider);
            await ref.read(peopleProvider.future);
          },
          child: ListView.builder(
            itemCount: people.length,
            itemBuilder: (context, index) {
              final person = people[index];

              // CHANGE 1 (this was the crash): no Row around the ListTile.
              // A ListTile directly inside a Row has unbounded width, which
              // throws a layout error. The buttons go in `trailing` instead.
              return ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PersonDetailScreen(person: person),
                    ),
                  );
                },
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(person.picture.thumbnail),
                ),
                title: Text(person.name.fullName),
                subtitle: Text(
                  '${person.location.city}, ${person.location.country}',
                ),
                // CHANGE 2: a small Row inside `trailing`. mainAxisSize.min makes
                // the Row take only the space it needs (required here).
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${person.dob.age}'),
                    // CHANGE 3: edit button -> opens the form in edit mode.
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                AddPersonScreen(person: person, id: index + 1),
                          ),
                        );
                      },
                    ),
                    // CHANGE 4: delete button with a confirm dialog.
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        final ok =
                            await _confirmDelete(context, person.name.fullName);
                        if (!ok) return;
                        try {
                          await ref
                              .read(peopleProvider.notifier)
                              .deletePerson(index + 1, person);
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Delete failed: $e')),
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            // CHANGE 5: every FAB on a screen needs its own heroTag.
            heroTag: 'refresh_people',
            onPressed: () {
              ref.invalidate(peopleProvider);
            },
            child: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 16),
          FloatingActionButton(
            heroTag: 'add_person',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddPersonScreen(),
                ),
              );
            },
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

// CHANGE 6: the confirm dialog used by the delete button.
// Navigator.pop(ctx, true/false) closes the dialog and RETURNS that value
// to the `await showDialog` line.
Future<bool> _confirmDelete(BuildContext context, String name) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete person?'),
      content: Text('Remove $name from the list?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return result ?? false; // tapping outside the dialog gives null, so treat it as "no"
}