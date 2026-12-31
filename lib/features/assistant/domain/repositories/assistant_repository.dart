import '../entities/assistant.dart';
import '../entities/assistant_control.dart';
import '../entities/trial.dart';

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

  /// The key only travels to the server. Nobody can read it back.
  Future<void> putKey(String model, String key);

  Future<void> removeKey(String model);

  /// The money, the limits and the pauses go on as they were.
  Future<void> restartTotals();

  Future<List<Trial>> trials();

  Future<TrialDetail> trial(String id);

  /// The next question starts another one.
  Future<void> finishTrial();

  Future<void> review(String turn, Review review, String? note);

  Future<void> eraseTrial(String id);

  Future<void> configure(
    AssistantControl seen, {
    required bool open,
    required String model,
    required int dollars,
    required bool testing,
  });
}
