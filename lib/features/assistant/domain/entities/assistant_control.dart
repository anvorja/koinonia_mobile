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
    this.testing = false,
    this.today = 0,
    this.level = BudgetLevel.normal,
    this.days = const [],
    this.totals = const {},
    this.countedSince,
  });

  factory AssistantControl.fromJson(Map<String, dynamic> json) =>
      AssistantControl(
        open: json['open'] as bool,
        model: json['model'] as String,
        dollars: json['dollars'] as int,
        testing: json['testing'] as bool? ?? false,
        version: json['version'] as int,
        policyReady: json['policyReady'] as bool,
        spent: (json['spent'] as num).toDouble(),
        today: (json['today'] as num? ?? 0).toDouble(),
        level: switch (json['level']) {
          'ALERT' => BudgetLevel.alert,
          'ECONOMY' => BudgetLevel.economy,
          'CLOSED' => BudgetLevel.closed,
          _ => BudgetLevel.normal,
        },
        options: [
          for (final each in json['options'] as List<dynamic>)
            ModelOption.fromJson(each as Map<String, dynamic>),
        ],
        days: [
          for (final each in json['days'] as List<dynamic>)
            SpentDay.fromJson(each as Map<String, dynamic>),
        ],
        totals: _add(json['totals'] as List<dynamic>? ?? const []),
        countedSince: DateTime.tryParse(json['countedSince'] as String? ?? ''),
      );

  /// The totals of every day, together.
  static Map<String, int> _add(List<dynamic> days) {
    final all = <String, int>{};
    for (final each in days.cast<Map<String, dynamic>>()) {
      final amount = each['amount'] as int;
      all.update(
        each['what'] as String,
        (before) => before + amount,
        ifAbsent: () => amount,
      );
    }
    return all;
  }

  static const maxDollars = 100;

  final bool open;
  final String model;

  /// The most it may cost in a month.
  final int dollars;

  /// Whether who runs the platform asks without limits of their own.
  final bool testing;
  final int version;

  /// Whether the privacy policy already explains it.
  final bool policyReady;
  final double spent;
  final double today;
  final BudgetLevel level;
  final List<ModelOption> options;
  final List<SpentDay> days;

  /// How the questions of the last 30 days ended. Never who asked.
  final Map<String, int> totals;

  /// When they were put to zero; null if never.
  final DateTime? countedSince;

  int count(List<String> kinds) =>
      kinds.fold(0, (all, kind) => all + (totals[kind] ?? 0));

  /// What one model used in the month of [now].
  ({int questions, int tokens, double cost}) monthOf(
    String model,
    DateTime now,
  ) {
    var (questions, tokens, cost) = (0, 0, 0.0);
    for (final each in days) {
      if (each.model != model ||
          each.day.year != now.year ||
          each.day.month != now.month) {
        continue;
      }
      questions += each.questions;
      tokens += each.tokens;
      cost += each.cost;
    }
    return (questions: questions, tokens: tokens, cost: cost);
  }

  /// The same, day by day from the first one of the month.
  List<int> daily(String model, DateTime now, int Function(SpentDay day) of) {
    final values = List.filled(DateTime(now.year, now.month + 1, 0).day, 0);
    for (final each in days) {
      if (each.model == model &&
          each.day.year == now.year &&
          each.day.month == now.month) {
        values[each.day.day - 1] += of(each);
      }
    }
    return values;
  }

  String titleOf(String model) =>
      options.where((each) => each.model == model).firstOrNull?.title ?? model;

  /// Why it cannot open with that model; null when it can.
  String? blockedWith(String model) {
    final chosen = options.where((each) => each.model == model).firstOrNull;
    if (chosen == null || !chosen.ready) {
      return 'Falta la clave de ${chosen?.company ?? 'la empresa'}. Ponla en '
          '«Claves».';
    }
    return policyReady
        ? null
        : 'La política de datos todavía no explica el asistente.';
  }
}

/// How much of the month is left to spend.
enum BudgetLevel { normal, alert, economy, closed }

class ModelOption {
  const ModelOption({
    required this.model,
    required this.company,
    required this.title,
    required this.ready,
    this.balance,
    this.keyEnding,
    this.keySince,
  });

  factory ModelOption.fromJson(Map<String, dynamic> json) => ModelOption(
    model: json['model'] as String,
    company: json['company'] as String,
    title: json['title'] as String,
    ready: json['ready'] as bool,
    balance: json['balance'] as String?,
    keyEnding: json['keyEnding'] as String?,
    keySince: DateTime.tryParse(json['keySince'] as String? ?? ''),
  );

  final String model;
  final String company;
  final String title;

  /// Whether the server has its key.
  final bool ready;

  /// Only some companies tell it.
  final String? balance;

  /// Last letters of its key; null without one, or when it came with the server.
  final String? keyEnding;
  final DateTime? keySince;
}

class SpentDay {
  const SpentDay({
    required this.day,
    required this.model,
    required this.questions,
    required this.useless,
    required this.cost,
    this.tokens = 0,
  });

  factory SpentDay.fromJson(Map<String, dynamic> json) => SpentDay(
    day: DateTime.parse(json['day'] as String),
    model: json['model'] as String,
    questions: json['questions'] as int,
    useless: json['useless'] as int,
    cost: (json['cost'] as num).toDouble(),
    tokens: (json['read'] as int) + (json['written'] as int),
  );

  final DateTime day;
  final String model;
  final int questions;

  /// Those that nobody got an answer for.
  final int useless;
  final double cost;

  /// Read and written.
  final int tokens;
}
