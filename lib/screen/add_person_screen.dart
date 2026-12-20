import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_demo/controller/people_provider.dart';
import 'package:riverpod_demo/model/api_model.dart';

class AddPersonScreen extends ConsumerStatefulWidget {
  const AddPersonScreen({super.key});

  @override
  ConsumerState<AddPersonScreen> createState() => _AddPersonScreenState();
}

class _AddPersonScreenState extends ConsumerState<AddPersonScreen> {
  final _formKey = GlobalKey<FormState>();

  // values collected by onSaved
  String _first = '';
  String _last = '';
  String _email = '';
  String _phone = '';
  String _city = '';
  String _country = '';
  int _age = 0;

  bool _saving = false;

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Required' : null;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;   // run all validators
    _formKey.currentState!.save();                     // run all onSaved

    final person = Person(
      gender: 'other',
      name: Name(title: '', first: _first, last: _last),
      location: Location(
        streetNumber: 0,
        streetName: '',
        city: _city,
        state: '',
        country: _country,
        postcode: '',
        coordinates: Coordinates(latitude: 0, longitude: 0),
      ),
      email: _email,
      phone: _phone,
      dob: Dob(date: DateTime(DateTime.now().year - _age, 1, 1), age: _age),
      picture: Picture(
        large: 'https://randomuser.me/api/portraits/lego/1.jpg',
        medium: 'https://randomuser.me/api/portraits/lego/1.jpg',
        thumbnail: 'https://randomuser.me/api/portraits/lego/1.jpg',
      ),
      nationality: '',
    );

    setState(() => _saving = true);
    try {
      await ref.read(peopleProvider.notifier).addPerson(person);
      if (mounted) Navigator.pop(context);             // go back to the list
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Add failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Person')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              decoration: const InputDecoration(labelText: 'First name'),
              validator: _required,
              onSaved: (v) => _first = v!.trim(),
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Last name'),
              validator: _required,
              onSaved: (v) => _last = v!.trim(),
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: (v) =>
                  (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
              onSaved: (v) => _email = v!.trim(),
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Phone'),
              keyboardType: TextInputType.phone,
              onSaved: (v) => _phone = v!.trim(),
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Age'),
              keyboardType: TextInputType.number,
              validator: (v) {
                final n = int.tryParse(v ?? '');
                return (n == null || n < 0 || n > 120) ? 'Enter an age (0-120)' : null;
              },
              onSaved: (v) => _age = int.parse(v!),
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: 'City'),
              validator: _required,
              onSaved: (v) => _city = v!.trim(),
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Country'),
              validator: _required,
              onSaved: (v) => _country = v!.trim(),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                minimumSize: const Size.fromHeight(40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save', style: TextStyle(fontSize: 16,color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}