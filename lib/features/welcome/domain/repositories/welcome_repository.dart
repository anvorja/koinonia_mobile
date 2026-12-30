import '../entities/church.dart';
import '../entities/welcome_content.dart';

abstract interface class WelcomeRepository {
  Future<List<WelcomeContent>> contents();
  Future<Church> church();

  /// The invitation to its WhatsApp group, or null when there is none.
  Future<String?> groupLink();
}
