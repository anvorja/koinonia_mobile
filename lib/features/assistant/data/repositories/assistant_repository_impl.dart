import '../../../../core/network/api_client.dart';
import '../../domain/entities/assistant.dart';
import '../../domain/entities/assistant_control.dart';
import '../../domain/entities/trial.dart';
import '../../domain/repositories/assistant_repository.dart';

class AssistantRepositoryImpl implements AssistantRepository {
  const AssistantRepositoryImpl(this._api);

  static const _mine = '/api/v1/me/assistant';
  static const _control = '/api/v1/admin/assistant';
  static const _trials = '$_control/trials';
  static const _office = '$_control/requests';

  final ApiClient _api;

  @override
  Future<Assistant> mine() async => Assistant.fromJson(await _api.get(_mine));

  @override
  Future<Answer> ask(String question) async => Answer.fromJson(
    await _api.post<Map<String, dynamic>>('$_mine/questions', {
      'text': question,
    }, wait: const Duration(seconds: 40)),
  );

  @override
  Future<void> sendToPerson(String question) =>
      _api.post<Object?>('$_mine/requests', {'text': question});

  @override
  Future<void> withdraw(String id) => _api.delete('$_mine/requests/$id');

  @override
  Future<List<SentQuestion>> received() async => [
    for (final each in await _api.get<List<dynamic>>(_office))
      SentQuestion.fromJson(each as Map<String, dynamic>),
  ];

  @override
  Future<void> answer(SentQuestion question, String words) =>
      _api.post<Object?>('$_office/${question.id}/answer', {
        'answer': words,
        'version': question.version,
      });

  @override
  Future<AssistantControl> control() async =>
      AssistantControl.fromJson(await _api.get(_control));

  @override
  Future<String?> balance(String model) async {
    final json = await _api.get<Map<String, dynamic>>(
      '$_control/balance?model=$model',
    );
    return json['balance'] as String?;
  }

  @override
  Future<void> putKey(String model, String key) =>
      _api.put<Object?>('$_control/key', {'model': model, 'key': key});

  @override
  Future<void> removeKey(String model) =>
      _api.post<Object?>('$_control/key/removal', {'model': model});

  @override
  Future<void> restartTotals() =>
      _api.post<Object?>('$_control/totals/restart', const {});

  @override
  Future<List<Trial>> trials() async => [
    for (final each in await _api.get<List<dynamic>>(_trials))
      Trial.fromJson(each as Map<String, dynamic>),
  ];

  @override
  Future<TrialDetail> trial(String id) async {
    final json = await _api.get<Map<String, dynamic>>('$_trials/$id');
    return (
      trial: Trial.fromJson(json['trial'] as Map<String, dynamic>),
      turns: [
        for (final each in json['turns'] as List<dynamic>)
          TrialTurn.fromJson(each as Map<String, dynamic>),
      ],
    );
  }

  @override
  Future<void> finishTrial() =>
      _api.post<Object?>('$_trials/closure', const {});

  @override
  Future<void> review(String turn, Review review, String? note) =>
      _api.put<Object?>('$_trials/turns/$turn', {
        'review': review.name.toUpperCase(),
        'note': note,
      });

  @override
  Future<void> eraseTrial(String id) => _api.delete('$_trials/$id');

  @override
  Future<void> configure(
    AssistantControl seen, {
    required bool open,
    required String model,
    required int dollars,
    required bool testing,
  }) => _api.put<Object?>(_control, {
    'open': open,
    'model': model,
    'dollars': dollars,
    'testing': testing,
    'version': seen.version,
  });
}
