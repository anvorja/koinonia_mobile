import '../../../../core/network/api_client.dart';
import '../../domain/entities/assistant.dart';
import '../../domain/entities/assistant_control.dart';
import '../../domain/repositories/assistant_repository.dart';

class AssistantRepositoryImpl implements AssistantRepository {
  const AssistantRepositoryImpl(this._api);

  static const _mine = '/api/v1/me/assistant';
  static const _control = '/api/v1/admin/assistant';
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
