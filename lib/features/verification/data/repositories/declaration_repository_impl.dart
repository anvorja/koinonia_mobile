import '../../../../core/dates/church_dates.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/declaration.dart';
import '../../domain/repositories/declaration_repository.dart';

class DeclarationRepositoryImpl implements DeclarationRepository {
  const DeclarationRepositoryImpl(this._api);

  static const _path = '/api/v1/me/declaration';

  final ApiClient _api;

  @override
  Future<SentDeclaration?> own() async =>
      SentDeclaration.fromJson(await _api.get(_path));

  @override
  Future<void> send(Declaration declaration) =>
      _api.put<Map<String, dynamic>>(_path, {
        'legalName': declaration.legalName,
        'birthDate': _iso(declaration.birthDate),
        'membership': declaration.relation.code,
        'attendingSince': _iso(declaration.attendingSince),
        'baptism': declaration.baptism.code,
        'phone': declaration.phone,
        'reference': declaration.reference,
      });

  @override
  Future<void> withdraw() => _api.delete(_path);

  static String? _iso(DateTime? day) => day == null ? null : toIsoDay(day);
}
