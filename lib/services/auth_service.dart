import 'package:gym_mobile/features/auth/data/auth_repository.dart';
import 'package:gym_mobile/features/auth/models/local_user.dart';
import 'package:gym_mobile/model/User.dart';

class AuthService {
  AuthService({AuthRepository? repository})
      : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;

  Future<bool> login(User user) async {
    final loggedIn = await _repository.login(user.email, user.password);
    return loggedIn != null;
  }

  Future<LocalUser> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) {
    return _repository.register(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
    );
  }

  Future<LocalUser?> getLoggedInUser() => _repository.getLoggedInUser();

  Future<LocalUser> updateProfile(LocalUser user) => _repository.updateProfile(user);

  Future<void> logout() => _repository.logout();
}
