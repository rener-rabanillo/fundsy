/// The user's financial data as a whole.
abstract interface class AppDataRepository {
  /// Deletes every account, category, transaction, transfer, budget, goal,
  /// scheduled transaction and reminder, plus this device's notifications, in
  /// one go. Each delete is queued for upload, so it reaches the server and
  /// the user's other devices. The profile and the settings stay.
  Future<void> eraseFinancialData();
}
