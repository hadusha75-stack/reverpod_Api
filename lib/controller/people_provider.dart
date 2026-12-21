import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_demo/model/api_model.dart';
import 'package:riverpod_demo/service/api_service.dart';



// 1. Provides the service itself
final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

// 2. Provides the list of people (loading / error / data are handled for you)
class PeopleNotifier extends AsyncNotifier<List<Person>> {
  @override
  Future<List<Person>> build() {
    final api = ref.watch(apiServiceProvider);
    return api.fetchPeople(count: 1080);
  }
   Future<void> addPerson(Person person) async {
    final api = ref.read(apiServiceProvider);
    final created = await api.createPerson(person);   // 1 and 2: POST, then wait
    final current = state.value ?? [];                // the list we have now
    state = AsyncData([created, ...current]);         // 3: new list, new person first
 
  }
  Future<void> updatePerson(int id, Person old, Person updated) async {
    final api = ref.read(apiServiceProvider);
    final updatedPerson = await api.updateUser(id, updated); // 1 and 2: PUT, then wait
    final current = state.value ?? [];                       // the list we have now
    final index = current.indexWhere((p) => p == old);       // find the old person
    if (index != -1) {
      final newList = [...current];                          // copy the list
      newList[index] = updatedPerson;                        // replace with updated
      state = AsyncData(newList);                            // 3: new list, updated person
    }
  }
  Future<void> deletePerson(int id, Person person) async {
  final api = ref.read(apiServiceProvider);
  await api.deleteUser(id);
  final current = state.value ?? [];
  state = AsyncData(current.where((p) => !identical(p, person)).toList());
}
}

final peopleProvider =
    AsyncNotifierProvider<PeopleNotifier, List<Person>>(PeopleNotifier.new);
    // PeopleNotifier.new is a tear-off constructor that creates a new instance of PeopleNotifier.
    // and use it to create a new instance of PeopleNotifier when the provider is first accessed