import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../../domain/entities/app_user.dart';

class UserModel extends AppUser {
  const UserModel({required super.uid, required super.email});

  factory UserModel.fromFirebase(fb.User user) =>
      UserModel(uid: user.uid, email: user.email ?? '');
}
