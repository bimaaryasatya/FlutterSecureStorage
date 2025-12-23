import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

// Service ini menangani autentikasi dan penyimpanan token
class AuthService {
  // Instance dari FlutterSecureStorage
  final _storage = const FlutterSecureStorage();

  // Kunci storage
  static const _tokenKey = 'jwt_token';
  static const _usernameKey = 'username';

  // Base URL API
  static const String _baseUrl = 'https://freeapi.tahuaci.com/api';

  // Fungsi untuk login
  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        body: {
          'email': email,
          'password': password,
        },
      );

      print('Login Status Code: ${response.statusCode}');
      print('Login Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Cek struktur response dari API TahuCoding
        // Kadang data ada di dalam "data", kadang langsung
        // Berdasarkan dokumentasi: 
        // { "status": "success", "data": { "user": {...}, "token": "..." } }
        
        if (data['status'] == 'success' && data['data'] != null) {
          final token = data['data']['token'];
          final user = data['data']['user'];
          final userName = user['name'] ?? email;

          // Simpan token dan username
          await _storage.write(key: _tokenKey, value: token);
          await _storage.write(key: _usernameKey, value: userName);
          return true;
        }
      }
      return false;
    } catch (e) {
      print('Error Login: $e');
      return false;
    }
  }

  // Fungsi untuk register
  Future<bool> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/register'),
        body: {
          'name': name,
          'email': email,
          'password': password,
        },
      );

      print('Register Status Code: ${response.statusCode}');
      print('Register Response: ${response.body}');

      if (response.statusCode == 201) { // 201 Created
        final data = jsonDecode(response.body);
        
        if (data['status'] == 'success' && data['data'] != null) {
          final token = data['data']['token'];
          
          // Simpan token untuk auto-login setelah register
          await _storage.write(key: _tokenKey, value: token);
          await _storage.write(key: _usernameKey, value: name);
          
          return true;
        }
      }
      return false;
    } catch (e) {
      print('Error Register: $e');
      return false;
    }
  }

  // Fungsi untuk logout
  Future<void> logout() async {
    try {
      // Ambil token untuk Authorization header
      final token = await getToken();
      
      if (token != null) {
        // Panggil API logout (optional, tapi good practice)
        await http.post(
          Uri.parse('$_baseUrl/logout'),
          headers: {
            'Authorization': 'Bearer $token',
          },
        );
      }
    } catch (e) {
      // Ignore error saat logout (misal token expired)
      print('Logout error: $e');
    } finally {
      // Hapus data lokal apapun yang terjadi di server
      await _storage.deleteAll();
    }
  }

  // Fungsi untuk mengambil token yang tersimpan
  Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  // Fungsi untuk mengambil username yang tersimpan
  Future<String?> getUsername() async {
    return await _storage.read(key: _usernameKey);
  }
}
