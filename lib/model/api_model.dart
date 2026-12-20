class Name {
  final String title;
  final String first;
  final String last;

  Name({required this.title, required this.first, required this.last});

  factory Name.fromJson(Map<String, dynamic> json) =>
      Name(title: json['title'], first: json['first'], last: json['last']);
  Map<String, dynamic> toJson() => {
    'title': title,
    'first': first,
    'last': last,
  };

  String get fullName => '$title $first $last';

  @override
  String toString() => fullName;
}

class Coordinates {
  final double latitude;
  final double longitude;

  Coordinates({required this.latitude, required this.longitude});

  factory Coordinates.fromJson(Map<String, dynamic> json) => Coordinates(
    latitude: double.parse(json['latitude'].toString()),
    longitude: double.parse(json['longitude'].toString()),
  );

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
  };

  @override
  String toString() => '($latitude, $longitude)';
}

class Location {
  final int streetNumber;
  final String streetName;
  final String city;
  final String state;
  final String country;
  final String postcode;
  final Coordinates coordinates;

  Location({
    required this.streetNumber,
    required this.streetName,
    required this.city,
    required this.state,
    required this.country,
    required this.postcode,
    required this.coordinates,
  });

  factory Location.fromJson(Map<String, dynamic> json) => Location(
    streetNumber: json['street']['number'],
    streetName: json['street']['name'],
    city: json['city'],
    state: json['state'],
    country: json['country'],
    postcode: json['postcode'].toString(),
    coordinates: Coordinates.fromJson(json['coordinates']),
  );

  Map<String, dynamic> toJson() => {
    'street': {'number': streetNumber, 'name': streetName},
    'city': city,
    'state': state,
    'country': country,
    'postcode': postcode,
    'coordinates': coordinates.toJson(),
  };

  String get address => '$streetNumber $streetName, $city, $state, $country';

  @override
  String toString() => address;
}

class Dob {
  final DateTime date;
  final int age;

  Dob({required this.date, required this.age});

  factory Dob.fromJson(Map<String, dynamic> json) =>
      Dob(date: DateTime.parse(json['date']), age: json['age']);

  Map<String, dynamic> toJson() => {'date': date.toIso8601String(), 'age': age};
}

class Picture {
  final String large;
  final String medium;
  final String thumbnail;

  Picture({required this.large, required this.medium, required this.thumbnail});

  factory Picture.fromJson(Map<String, dynamic> json) => Picture(
    large: json['large'],
    medium: json['medium'],
    thumbnail: json['thumbnail'],
  );

  Map<String, dynamic> toJson() => {
    'large': large,
    'medium': medium,
    'thumbnail': thumbnail,
  };
}

class Person {
  final String gender;
  final Name name;
  final Location location;
  final String email;
  final String phone;
  final Dob dob;
  final Picture picture;
  final String nationality;

  Person({
    required this.gender,
    required this.name,
    required this.location,
    required this.email,
    required this.phone,
    required this.dob,
    required this.picture,
    required this.nationality,
  });

  factory Person.fromJson(Map<String, dynamic> json) => Person(
    gender: json['gender'],
    name: Name.fromJson(json['name']),
    location: Location.fromJson(json['location']),
    email: json['email'],
    phone: json['phone'],
    dob: Dob.fromJson(json['dob']),
    picture: Picture.fromJson(json['picture']),
    nationality: json['nat'],
  );

  Map<String, dynamic> toJson() => {
    'gender': gender,
    'name': name.toJson(),
    'location': location.toJson(),
    'email': email,
    'phone': phone,
    'dob': dob.toJson(),
    'picture': picture.toJson(),
    'nat': nationality,
  };

  @override
  String toString() =>
      '$name | ${dob.age} | $email | ${location.city}, ${location.country}';
}
