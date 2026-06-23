import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopr/features/auth/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});