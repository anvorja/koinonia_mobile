import '../entities/assistant.dart';
import '../entities/assistant_control.dart';

abstract interface class AssistantRepository {
  Future<Assistant> mine();

  Future<Answer> ask(String question);

  /// A person of the church will read it.
  Future<void> sendToPerson(String question);

  Future<void> withdraw(String id);

  /// What waits for the office, and what it answered.
  Future<List<SentQuestion>> received();

  Future<void> answer(SentQuestion question, String words);

  /// Who answers, whether it is open and what it costs.
  Future<AssistantControl> control();

  /// Asked to its company now. Null when the company never says it.
  Future<String?> balance(String model);

  Future<void> configure(
    AssistantControl seen, {
    required bool open,
    required String model,
    required int dollars,
    required bool testing,
  });
}
