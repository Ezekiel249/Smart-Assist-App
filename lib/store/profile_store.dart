import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';
import '../repositories/base_repository.dart';

class ProfileStore extends ChangeNotifier {
  final UserRepository _repository;
  UserProfile? _profile;
  bool _isLoading = false;

  ProfileStore(this._repository) {
    loadProfile();
  }

  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;

  Future<void> loadProfile() async {
    _isLoading = true;
    notifyListeners();
    
    _profile = await _repository.getUserProfile('1');
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> update({String? name, String? email, String? bio, String? role}) async {
    if (_profile == null) return;

    _profile = _profile!.copyWith(
      name: name,
      email: email,
      bio: bio,
      role: role,
    );
    
    await _repository.saveUserProfile(_profile!);
    notifyListeners();
  }
}