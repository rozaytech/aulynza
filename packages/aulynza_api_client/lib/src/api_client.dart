import 'dart:io';
import 'package:dio/dio.dart';

class ApiClient {
  final Dio _dio;
  String? _token;

  ApiClient({String? baseUrl})
      : _dio = Dio(BaseOptions(
          // A URL é lida da variável de ambiente API_URL em produção, ou usa localhost por defeito
          baseUrl: baseUrl ?? const String.fromEnvironment('API_URL', defaultValue: 'http://localhost:3333/v1'),
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        )) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_token != null) {
          options.headers['Authorization'] = 'Bearer $_token';
        }
        return handler.next(options);
      },
    ));
  }

  String? get token => _token;

  // --- AUTENTICAÇÃO ---

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {'email': email, 'password': password});
      final data = response.data;
      _token = data['token'];
      return data['user'];
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) throw Exception('Credenciais Inválidas.');
      throw Exception('Erro de Ligação à API.');
    }
  }

  Future<void> changePassword(String newPassword) async {
    try {
      await _dio.post('/auth/change-password', data: {'newPassword': newPassword});
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Erro ao Alterar a Palavra-Passe.');
    }
  }

  // --- SINCRONIZAÇÃO (DESKTOP -> CLOUD) ---

  Future<Map<String, dynamic>> syncGuardian({
    required String name,
    required String email,
    required String phone,
    required String studentName,
    required String className,
  }) async {
    try {
      final res = await _dio.post('/sync/guardian', data: {
        'name': name,
        'email': email,
        'phone': phone,
        'studentName': studentName,
        'className': className,
      });
      return res.data;
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Erro ao Sincronizar Encarregado.');
    }
  }

  Future<Map<String, dynamic>> syncGuardiansBulk(List<Map<String, dynamic>> guardians) async {
    try {
      final res = await _dio.post('/sync/guardians/bulk', data: {'guardians': guardians});
      return res.data;
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Erro ao Sincronizar em Lote.');
    }
  }

  Future<void> syncStudents(List<Map<String, dynamic>> students) async {
    try {
      await _dio.post('/sync/students', data: {'students': students});
    } on DioException catch (e) {
      throw Exception('Erro ao Sincronizar Alunos: ${e.message}');
    }
  }

  Future<void> syncGrades(List<Map<String, dynamic>> grades) async {
    try {
      await _dio.post('/sync/grades', data: {'grades': grades});
    } on DioException catch (e) {
      throw Exception('Erro ao Sincronizar Notas: ${e.message}');
    }
  }

  Future<void> syncAttendance(List<Map<String, dynamic>> attendance) async {
    try {
      await _dio.post('/sync/attendance', data: {'attendance': attendance});
    } on DioException catch (e) {
      throw Exception('Erro ao Sincronizar Assiduidade: ${e.message}');
    }
  }

  Future<void> syncPayments(List<Map<String, dynamic>> payments) async {
    try {
      await _dio.post('/sync/payments', data: {'payments': payments});
    } on DioException catch (e) {
      throw Exception('Erro ao Sincronizar Pagamentos: ${e.message}');
    }
  }

  // --- COMUNICADOS ---

  Future<void> createAnnouncement({
    required String title,
    required String content,
    required String authorName,
    String? filePath,
    String? fileType,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        'title': title,
        'content': content,
        'authorName': authorName,
      });

      if (filePath != null && filePath.isNotEmpty) {
        formData.files.add(MapEntry(
          'file',
          await MultipartFile.fromFile(filePath, filename: filePath.split('/').last),
        ));
      }

      await _dio.post('/portal/announcements', data: formData);
    } on DioException catch (e) {
      throw Exception('Erro ao publicar na nuvem: ${e.message}');
    }
  }

  // --- PORTAL DO ENCARREGADO ---

  Future<Map<String, dynamic>> getDashboardData() async {
    try {
      final response = await _dio.get('/portal/dashboard');
      return response.data;
    } on DioException catch (e) {
      throw Exception('Erro ao Carregar Dados: ${e.message}');
    }
  }

  Future<List<dynamic>> getGrades() async {
    try {
      final response = await _dio.get('/portal/grades');
      return response.data;
    } on DioException catch (e) {
      throw Exception('Erro ao Carregar Notas: ${e.message}');
    }
  }

  Future<List<dynamic>> getAttendance() async {
    try {
      final response = await _dio.get('/portal/attendance');
      return response.data;
    } on DioException catch (e) {
      throw Exception('Erro ao Carregar Assiduidade: ${e.message}');
    }
  }

  Future<List<dynamic>> getFinance() async {
    try {
      final response = await _dio.get('/portal/finance');
      return response.data;
    } on DioException catch (e) {
      throw Exception('Erro ao Carregar Financeiro: ${e.message}');
    }
  }

  Future<List<dynamic>> getAnnouncements() async {
    try {
      final response = await _dio.get('/portal/announcements');
      return response.data;
    } on DioException catch (e) {
      throw Exception('Erro ao Carregar Comunicados: ${e.message}');
    }
  }
}