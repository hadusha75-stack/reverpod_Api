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
}

final peopleProvider =
    AsyncNotifierProvider<PeopleNotifier, List<Person>>(PeopleNotifier.new);
    // PeopleNotifier.new is a tear-off constructor that creates a new instance of PeopleNotifier.
    // and use it to create a new instance of PeopleNotifier when the provider is first accessed.