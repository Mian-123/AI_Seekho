// Singleton cache for pipeline results — shared across screens
class BookingRepository {
  static final BookingRepository _instance = BookingRepository._internal();
  factory BookingRepository() => _instance;
  BookingRepository._internal();

  // Last pipeline result from backend
  Map<String, dynamic>? lastBooking;
  List<Map<String, dynamic>> providers = [];
  List<Map<String, dynamic>> agentTraces = [];
  String? selectedProvider;
  double totalDurationSec = 0;

  void reset() {
    lastBooking = null;
    providers = [];
    agentTraces = [];
    selectedProvider = null;
    totalDurationSec = 0;
  }
}
