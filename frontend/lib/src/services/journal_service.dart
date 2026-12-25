
import 'package:frontend/src/services/auth_service.dart';

import '../models/journal.dart';

class JournalService {
  static Journal? journal;
  AuthService authService = AuthService();

  JournalService._privateConstructor();

  static final JournalService _instance = JournalService._privateConstructor();

  factory JournalService() {
    return _instance;
  }
}