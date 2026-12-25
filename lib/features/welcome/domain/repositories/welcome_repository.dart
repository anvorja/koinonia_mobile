import '../entities/welcome_content.dart';

abstract interface class WelcomeRepository {
  Future<List<WelcomeContent>> contents();
}
