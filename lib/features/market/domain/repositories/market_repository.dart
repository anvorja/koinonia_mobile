import '../entities/market.dart';

abstract interface class MarketRepository {
  Future<Market> all();

  /// A new one, or a correction of [known].
  Future<void> save(AdDetails details, {OwnAd? known});

  Future<void> confirm(OwnAd ad);

  Future<void> close(OwnAd ad);

  Future<List<ReceivedApplication>> received(String adId);

  Future<void> answer(
    String applicationId,
    String? reply, {
    required bool chosen,
  });

  Future<void> apply(String jobId, String message, {required bool sharesPhone});

  Future<void> withdraw(String applicationId);

  Future<List<ReviewedAd>> board();

  Future<void> publish(ReviewedAd reviewed);

  /// Also takes back what was published.
  Future<void> refuse(ReviewedAd reviewed, String reason);

  /// Only who runs the platform, and only what is published.
  Future<void> takeDown(String adId, String reason);
}
