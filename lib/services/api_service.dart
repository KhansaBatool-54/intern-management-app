import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String _baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://intern-management-app-gws.vercel.app/api',
);

class ApiService {
  // Singleton
  ApiService._();
  static final ApiService instance = ApiService._();

  String? _token;

  // ── Token storage ──────────────────────────────────────────────────────────

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  Future<void> _saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  bool get isLoggedIn => _token != null;

  // ── HTTP helpers ───────────────────────────────────────────────────────────

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<dynamic> _get(String path) async {
    final res = await http.get(Uri.parse('$_baseUrl$path'), headers: _headers);
    return _parse(res);
  }

  Future<dynamic> _post(String path, Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse('$_baseUrl$path'),
      headers: _headers,
      body: jsonEncode(body),
    );
    return _parse(res);
  }

  Future<dynamic> _put(String path, Map<String, dynamic> body) async {
    final res = await http.put(
      Uri.parse('$_baseUrl$path'),
      headers: _headers,
      body: jsonEncode(body),
    );
    return _parse(res);
  }

  Future<dynamic> _patch(String path, [Map<String, dynamic>? body]) async {
    final res = await http.patch(
      Uri.parse('$_baseUrl$path'),
      headers: _headers,
      body: body != null ? jsonEncode(body) : null,
    );
    return _parse(res);
  }

  Future<dynamic> _delete(String path) async {
    final res = await http.delete(Uri.parse('$_baseUrl$path'), headers: _headers);
    return _parse(res);
  }

  dynamic _parse(http.Response res) {
    final body = jsonDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    throw ApiException(body['message'] ?? 'Request failed (${res.statusCode})');
  }

  // ── Auth ───────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> login(String email, String password) async {
    final data = await _post('/auth/login', {'email': email, 'password': password});
    await _saveToken(data['token'] as String);
    return data['user'] as Map<String, dynamic>;
  }

  Future<void> logout() => clearToken();

  // ── Dashboard ──────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getDashboardStats() async {
    return (await _get('/dashboard/stats')) as Map<String, dynamic>;
  }

  // ── Interns ────────────────────────────────────────────────────────────────

  Future<List<dynamic>> getInterns({String? status, String? search}) async {
    var path = '/interns';
    final params = <String, String>{};
    if (status != null && status != 'All') params['status'] = status;
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (params.isNotEmpty) {
      path += '?${params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')}';
    }
    return (await _get(path)) as List<dynamic>;
  }

  Future<Map<String, dynamic>> getIntern(String id) async {
    return (await _get('/interns/$id')) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> createIntern(Map<String, dynamic> data) async {
    return (await _post('/interns', data)) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateIntern(String id, Map<String, dynamic> data) async {
    return (await _put('/interns/$id', data)) as Map<String, dynamic>;
  }

  Future<void> deleteIntern(String id) async {
    await _delete('/interns/$id');
  }

  // ── Announcements ──────────────────────────────────────────────────────────

  Future<List<dynamic>> getAnnouncements({String? status}) async {
    var path = '/announcements';
    if (status != null) path += '?status=$status';
    return (await _get(path)) as List<dynamic>;
  }

  Future<Map<String, dynamic>> createAnnouncement(Map<String, dynamic> data) async {
    return (await _post('/announcements', data)) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateAnnouncement(String id, Map<String, dynamic> data) async {
    return (await _put('/announcements/$id', data)) as Map<String, dynamic>;
  }

  Future<void> incrementAnnouncementView(String id) async {
    await _patch('/announcements/$id/view');
  }

  Future<void> deleteAnnouncement(String id) async {
    await _delete('/announcements/$id');
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}
