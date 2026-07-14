import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

// ---------------------------------------------------------------------------
// JOB MODEL
// ---------------------------------------------------------------------------

class Job {
  final int id;
  final String title;
  final String companyName;
  final String companyLogo;
  final String category;
  final String jobType;
  final String location;
  final String salary;
  final String description;
  final String url;
  final String publicationDate;

  Job({
    required this.id,
    required this.title,
    required this.companyName,
    required this.companyLogo,
    required this.category,
    required this.jobType,
    required this.location,
    required this.salary,
    required this.description,
    required this.url,
    required this.publicationDate,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Untitled role',
      companyName: json['company_name'] ?? 'Unknown company',
      companyLogo: json['company_logo'] ?? '',
      category: json['category'] ?? 'General',
      jobType: json['job_type'] ?? 'Full time',
      location: json['candidate_required_location'] ?? 'Remote',
      salary: (json['salary'] == null || json['salary'] == '')
          ? 'Not disclosed'
          : json['salary'],
      description: json['description'] ?? '',
      url: json['url'] ?? '',
      publicationDate: json['publication_date'] ?? '',
    );
  }
}

// ---------------------------------------------------------------------------
// AUTH SERVICE (Mocked for UI Testing)
// ---------------------------------------------------------------------------

class AppUser {
  final String id;
  final String email;
  final String displayName;
  final bool emailVerified;

  AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    this.emailVerified = true,
  });
}

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal() {
    // Supabase ke auth state changes ko sun kar apna stream update karna
    _client.auth.onAuthStateChange.listen((data) {
      final session = data.session;
      _authStateController.add(_mapSession(session));
    });
  }

  final SupabaseClient _client = Supabase.instance.client;
  final _authStateController = StreamController<AppUser?>.broadcast();

  Stream<AppUser?> get authStateChanges => _authStateController.stream;

  AppUser? get currentUser => _mapSession(_client.auth.currentSession);

  AppUser? _mapSession(Session? session) {
    final user = session?.user;
    if (user == null) return null;
    return AppUser(
      id: user.id,
      email: user.email ?? '',
      displayName: user.userMetadata?['username'] ?? user.email?.split('@').first ?? 'User',
      emailVerified: user.emailConfirmedAt != null,
    );
  }

  Future<String?> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      await _client.auth.signUp(
        email: email,
        password: password,
        data: {'username': username},
      );
      return null; // success
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  Future<void> resendEmailVerification() async {
    final email = _client.auth.currentUser?.email;
    if (email != null) {
      await _client.auth.resend(type: OtpType.signup, email: email);
    }
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
      return null; // success
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
// ---------------------------------------------------------------------------
// JOB SERVICE (Remotive public API — no key required)
// ---------------------------------------------------------------------------

class JobService {
  static const String _baseUrl = 'https://remotive.com/api/remote-jobs';

  Future<List<Job>> fetchJobs({String category = '', String search = ''}) async {
    final params = <String, String>{};
    if (category.isNotEmpty) params['category'] = category;
    if (search.isNotEmpty) params['search'] = search;

    final uri = Uri.parse(_baseUrl).replace(queryParameters: params);
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to load jobs (${response.statusCode})');
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    final List<dynamic> jobsJson = data['jobs'] ?? [];

    return jobsJson.map((e) => Job.fromJson(e)).toList();
  }
}

const List<String> jobCategories = [
  'Software Development',
  'Design',
  'Marketing',
  'Sales / Business',
  'Customer Support',
  'Product',
  'Data Analysis',
  'DevOps / Sysadmin',
  'Finance / Legal',
  'Writing',
];