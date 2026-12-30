/// How the assistant works and what it has cost. Only who runs the platform
/// sees it, and it never says who asked nor what.
class AssistantControl {
  const AssistantControl({
    required this.open,
    required this.model,
    required this.dollars,
    required this.version,
    required this.policyReady,
    required this.spent,
    required this.options,
    this.days = const [],
  });

  factory AssistantControl.fromJson(Map<String, dynamic> json) =>
      AssistantControl(
        open: json['open'] as bool,
        model: json['model'] as String,
        dollars: json['dollars'] as int,
        version: json['version'] as int,
        policyReady: json['policyReady'] as bool,
        spent: (json['spent'] as num).toDouble(),
        options: [
          for (final each in json['options'] as List<dynamic>)
            ModelOption.fromJson(each as Map<String, dynamic>),
        ],
        days: [
          for (final each in json['days'] as List<dynamic>)
            SpentDay.fromJson(each as Map<String, dynamic>),
        ],
      );

  static const maxDollars = 100;

  final bool open;
  final String model;

  /// The most it may cost in a month.
  final int dollars;
  final int version;

  /// Whether the privacy policy already explains it.
  final bool policyReady;
  final double spent;
  final List<ModelOption> options;
  final List<SpentDay> days;

  String titleOf(String model) =>
      options.where((each) => each.model == model).firstOrNull?.title ?? model;

  /// Why it cannot open with that model; null when it can.
  String? blockedWith(String model) {
    final chosen = options.where((each) => each.model == model).firstOrNull;
    if (chosen == null || !chosen.ready) {
      return 'Falta la clave de ${chosen?.company ?? 'la empresa'}. Se pone en '
          'la web, en «Manejar el asistente».';
    }
    return policyReady
        ? null
        : 'La política de datos todavía no explica el asistente.';
  }
}

class ModelOption {
  const ModelOption({
    required this.model,
    required this.company,
    required this.title,
    required this.ready,
    this.balance,
  });

  factory ModelOption.fromJson(Map<String, dynamic> json) => ModelOption(
    model: json['model'] as String,
    company: json['company'] as String,
    title: json['title'] as String,
    ready: json['ready'] as bool,
    balance: json['balance'] as String?,
  );

  final String model;
  final String company;
  final String title;

  /// Whether the server has its key.
  final bool ready;

  /// Only some companies tell it.
  final String? balance;
}

class SpentDay {
  const SpentDay({
    required this.day,
    required this.model,
    required this.questions,
    required this.useless,
    required this.cost,
  });

  factory SpentDay.fromJson(Map<String, dynamic> json) => SpentDay(
    day: DateTime.parse(json['day'] as String),
    model: json['model'] as String,
    questions: json['questions'] as int,
    useless: json['useless'] as int,
    cost: (json['cost'] as num).toDouble(),
  );

  final DateTime day;
  final String model;
  final int questions;

  /// Those that nobody got an answer for.
  final int useless;
  final double cost;
}
