import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shopr/core/utils/provider/auth_provider.dart';
import 'package:shopr/features/auth/auth_repository.dart';

final authControllerProvider = StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return AuthController(authRepository);
});

class AuthController extends StateNotifier<AsyncValue<void>> {
  final AuthRepository _authRepository;

  AuthController(this._authRepository) : super(const AsyncData(null));

  Future<bool> login({required String email, required String password}) async {
    state = const AsyncLoading();
    try {
      await _authRepository.login(email: email, password: password);
      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }

  Future<bool> register({required String email, required String password}) async {
  state = const AsyncLoading();
  try {
    await _authRepository.register(email: email, password: password); 
    state = const AsyncData(null);
    return true;
  } catch (e, st) {
    state = AsyncError(e, st);
    return false;
  }
}
}