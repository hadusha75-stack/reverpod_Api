import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_demo/controller/people_provider.dart';
import 'package:riverpod_demo/model/api_model.dart';

class AddPersonScreen extends ConsumerStatefulWidget {
  final Person? person; // null = add mode, not null = edit mode
  final int? id; // stand-in id for the fake API (use person.id with a real backend)
  const AddPersonScreen({super.key, this.person, this.id});

  @override
  ConsumerState<AddPersonScreen> createState() => _AddPersonScreenState();
}

class _AddPersonScreenState extends ConsumerState<AddPersonScreen> {
  bool get _isEdit => widget.person != null;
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
    if (!_formKey.currentState!.validate()) return; // run all validators
    _formKey.currentState!.save(); // run all onSaved

    // CHANGE 1: remember the existing person (null when adding).
    final old = widget.person;

    // CHANGE 2: build the new Person. Fields the form does not edit
    // (gender, street, photo, coordinates...) are KEPT from `old` when editing,
    // and get default values when adding.  `old?.x ?? default` means:
    // "use old's value if we are editing, otherwise use the default".
    final person = Person(
      gender: old?.gender ?? 'other',
      name: Name(title: old?.name.title ?? '', first: _first, last: _last),
      location: Location(
        streetNumber: old?.location.streetNumber ?? 0,
        streetName: old?.location.streetName ?? '',
        city: _city,
        state: old?.location.state ?? '',
        country: _country,
        postcode: old?.location.postcode ?? '',
        coordinates:
            old?.location.coordinates ?? Coordinates(latitude: 0, longitude: 0),
      ),
      email: _email,
      phone: _phone,
      // CHANGE 3: if the age was not changed, keep the real date of birth.
      dob: (old != null && old.dob.age == _age)
          ? old.dob
          : Dob(date: DateTime(DateTime.now().year - _age, 1, 1), age: _age),
      picture: old?.picture ??
          Picture(
            large: 'https://randomuser.me/api/portraits/lego/1.jpg',
            medium: 'https://randomuser.me/api/portraits/lego/1.jpg',
            thumbnail: 'https://randomuser.me/api/portraits/lego/1.jpg',
          ),
      nationality: old?.nationality ?? '',
    );

    setState(() => _saving = true);
    try {
      // CHANGE 4: edit mode calls updatePerson, add mode calls addPerson.
      final notifier = ref.read(peopleProvider.notifier);
      if (old != null) {
        await notifier.updatePerson(widget.id!, old, person); // EDIT (PUT)
      } else {
        await notifier.addPerson(person); // ADD (POST)
      }
      if (mounted) Navigator.pop(context); // go back to the list
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          // CHANGE 5: message no longer says "Add" because it can be an edit.
          SnackBar(content: Text('Failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // CHANGE 6 (this fixes a compile error): `const` removed from Text,
      // because `_isEdit` is only known at runtime, so it cannot be const.
      appBar: AppBar(title: Text(_isEdit ? 'Edit Person' : 'Add Person')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              // CHANGE 7: initialValue pre-fills the field when editing
              // (it is null when adding, so the field starts empty).
              initialValue: widget.person?.name.first,
              decoration: const InputDecoration(labelText: 'First name'),
              validator: _required,
              onSaved: (v) => _first = v!.trim(),
            ),
            TextFormField(
              initialValue: widget.person?.name.last,
              decoration: const InputDecoration(labelText: 'Last name'),
              validator: _required,
              onSaved: (v) => _last = v!.trim(),
            ),
            TextFormField(
              initialValue: widget.person?.email,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: (v) =>
                  (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
              onSaved: (v) => _email = v!.trim(),
            ),
            TextFormField(
              initialValue: widget.person?.phone,
              decoration: const InputDecoration(labelText: 'Phone'),
              keyboardType: TextInputType.phone,
              onSaved: (v) => _phone = v!.trim(),
            ),
            TextFormField(
              // age is an int, so convert it to text for the field
              initialValue: widget.person?.dob.age.toString(),
              decoration: const InputDecoration(labelText: 'Age'),
              keyboardType: TextInputType.number,
              validator: (v) {
                final n = int.tryParse(v ?? '');
                return (n == null || n < 0 || n > 120)
                    ? 'Enter an age (0-120)'
                    : null;
              },
              onSaved: (v) => _age = int.parse(v!),
            ),
            TextFormField(
              initialValue: widget.person?.location.city,
              decoration: const InputDecoration(labelText: 'City'),
              validator: _required,
              onSaved: (v) => _city = v!.trim(),
            ),
            TextFormField(
              initialValue: widget.person?.location.country,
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
                  : Text(
                      // CHANGE 8: button text depends on the mode (so no const).
                      _isEdit ? 'Update' : 'Save',
                      style: const TextStyle(fontSize: 16, color: Colors.white),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}