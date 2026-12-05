import '../models/trip.dart';

class TripService {
  static Trip nextTrip() =>
      const Trip(from: 'CAI', to: 'DXB', gate: 'B12', boarding: '١٤:٢٠');
}
