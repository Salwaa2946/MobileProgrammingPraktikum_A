import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class UserProfile {
  final String nama;
  final String email;
  final DateTime bergabung;

  const UserProfile({
    required this.nama,
    required this.email,
    required this.bergabung,
  });


  String get inisial {
    final bagian = nama
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (bagian.isEmpty) return '?';
    if (bagian.length == 1) return bagian.first.substring(0, 1).toUpperCase();
    return (bagian.first.substring(0, 1) + bagian.last.substring(0, 1))
        .toUpperCase();
  }

  UserProfile copyWith({String? nama, String? email}) {
    return UserProfile(
      nama: nama ?? this.nama,
      email: email ?? this.email,
      bergabung: bergabung,
    );
  }

  Map<String, dynamic> toJson() => {
    'nama': nama,
    'email': email,
    'bergabung': bergabung.toIso8601String(),
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      nama: json['nama'] as String? ?? '',
      email: json['email'] as String? ?? '',
      bergabung: DateTime.tryParse(json['bergabung'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}


class ProfileService {
  static const String _key = 'profil_pengguna';


  Future<UserProfile?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(UserProfile profil) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(profil.toJson()));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}