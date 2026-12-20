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
        data: (ashenafi) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(peopleProvider);
            await ref.read(peopleProvider.future);
          },
          child: ListView.builder(
            itemCount: ashenafi.length,
            itemBuilder: (context, index) {
              final person = ashenafi[index];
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
                trailing: Text('${person.dob.age}'),
              );
            },
          ),
        ),
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: () {
              ref.invalidate(peopleProvider);
            },
            child: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 16),
          FloatingActionButton(
            heroTag: 'add_person',
            onPressed: () async {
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
