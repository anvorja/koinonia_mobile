import '../entities/newcomer.dart';

abstract interface class NewcomersRepository {
  /// Null when this person has not asked for company.
  Future<Company?> own();

  /// Asks, or corrects what was asked.
  Future<void> ask(Reach reach, String message, {required bool adult});

  Future<void> leave();

  /// For the welcome team.
  Future<NewcomerDesk> desk();

  Future<void> register(String name, Reach reach, {required bool allowed});

  /// Without [companion] it is the reader.
  Future<void> give(Newcomer person, {String? companion});

  Future<void> release(Newcomer person);

  Future<void> contacted(Newcomer person, String nextStep);

  Future<void> end(Newcomer person);
}
