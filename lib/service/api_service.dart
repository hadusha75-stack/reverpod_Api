import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:riverpod_demo/model/api_model.dart';



class ApiService {
  static const _randomUserUrl = 'https://randomuser.me/api';
  static const _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const _jsonHeaders = {'Content-Type': 'application/json'};

  // READ
  Future<List<Person>> fetchPeople({int count = 10}) async {
    final url = Uri.parse('$_randomUserUrl/?results=$count');
    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch people: ${response.statusCode}');
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    final List results = data['results'];
    return results.map<Person>((item) => Person.fromJson(item)).toList();
  }

  // CREATE
  Future<Person> createPerson(Person person) async {
    final url = Uri.parse('$_baseUrl/users');
    final response = await http.post(
      url,
      headers: _jsonHeaders,
      body: jsonEncode(person.toJson()),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to create: ${response.statusCode} ${response.body}');
    }
    return Person.fromJson(jsonDecode(response.body));
  }

  // UPDATE
  Future<Person> updateUser(int id, Person person) async {
    final url = Uri.parse('$_baseUrl/users/$id');
    final response = await http.put(
      url,
      headers: _jsonHeaders,
      body: jsonEncode(person.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update: ${response.statusCode} ${response.body}');
    }
    return Person.fromJson(jsonDecode(response.body));
  }

  // DELETE
  Future<void> deleteUser(int id) async {
    final url = Uri.parse('$_baseUrl/users/$id');
    final response = await http.delete(url);

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete: ${response.statusCode} ${response.body}');
    }
  }
}