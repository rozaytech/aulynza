import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_api_client/aulynza_api_client.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final authStateProvider = StateProvider<Map<String, dynamic>?>((ref) => null);

class AuthController {
  final Ref ref;
  AuthController(this.ref);

  Future<void> login(String email, String password) async {
    final apiClient = ref.read(apiClientProvider);
    final user = await apiClient.login(email, password);
    ref.read(authStateProvider.notifier).state = user;
  }

  Future<void> changePassword(String newPassword) async {
    final apiClient = ref.read(apiClientProvider);
    await apiClient.changePassword(newPassword);
    
    // Atualiza o estado para não pedir mais a senha
    final user = ref.read(authStateProvider);
    if (user != null) {
      final updatedUser = Map<String, dynamic>.from(user);
      updatedUser['must_change_password'] = false;
      ref.read(authStateProvider.notifier).state = updatedUser;
    }
  }

  void logout() {
    ref.read(authStateProvider.notifier).state = null;
  }
}

final authControllerProvider = Provider<AuthController>((ref) => AuthController(ref));