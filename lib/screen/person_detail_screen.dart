import 'package:flutter/material.dart';
import 'package:riverpod_demo/model/api_model.dart';

class PersonDetailScreen extends StatelessWidget {
  final Person person;                       // the data we receive

  const PersonDetailScreen({super.key, required this.person});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(person.name.fullName)),   // back arrow appears automatically
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 80,
              backgroundImage: NetworkImage(person.picture.large),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            person.name.fullName,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          ListTile(leading: const Icon(Icons.email), title: Text(person.email)),
          ListTile(leading: const Icon(Icons.phone), title: Text(person.phone)),
          ListTile(leading: const Icon(Icons.cake), title: Text('${person.dob.age} years old')),
          ListTile(leading: const Icon(Icons.location_on), title: Text(person.location.address)),
          ListTile(
            leading: const Icon(Icons.map),
            title: Text('Coordinates: ${person.location.coordinates}'),
          ),
        ],
      ),
    );
  }
}