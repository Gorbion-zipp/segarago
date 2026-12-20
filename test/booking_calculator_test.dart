import 'package:flutter_test/flutter_test.dart';
import 'package:fastboat_sanur_penida/models/booking_model.dart';
import 'package:fastboat_sanur_penida/services/booking_calculator.dart';

void main() {
  group('BookingCalculator - Kalkulasi Harga & Refund', () {
    test('1. 2 dewasa domestik sekali jalan = Rp400.000', () {
      final result = BookingCalculator.calculatePrice(
        origin: PassengerOrigin.domestic,
        adultCount: 2,
        childCount: 0,
        tripType: TripType.oneWay,
      );

      expect(result.finalTotal, 400000);
    });

    test(
      '2. 1 dewasa asing dan 1 anak asing pulang pergi = (Rp300.000 + Rp150.000) x 2 x 90% = Rp810.000',
      () {
        final result = BookingCalculator.calculatePrice(
          origin: PassengerOrigin.foreign,
          adultCount: 1,
          childCount: 1,
          tripType: TripType.roundTrip,
        );

        expect(result.oneWayTotal, 450000);
        expect(result.roundTripGrossTotal, 900000);
        expect(result.discountAmount, 90000);
        expect(result.finalTotal, 810000);
      },
    );

    test(
      '3. Batal 10 jam sebelum berangkat dari tiket Rp400.000 = refund Rp200.000 (50%)',
      () {
        final departureTime = DateTime(2026, 12, 10, 18, 0);
        final cancelTime = departureTime.subtract(const Duration(hours: 10));

        final refund = BookingCalculator.calculateRefund(
          totalPaid: 400000,
          departureDateTime: departureTime,
          cancelTime: cancelTime,
        );

        expect(refund.hoursBeforeDeparture, 10.0);
        expect(refund.refundPercentage, 50);
        expect(refund.refundAmount, 200000);
      },
    );

    test('Refund >= 24 jam sebelum berangkat = 75%', () {
      final departureTime = DateTime(2026, 12, 10, 18, 0);
      final cancelTime = departureTime.subtract(const Duration(hours: 24));

      final refund = BookingCalculator.calculateRefund(
        totalPaid: 400000,
        departureDateTime: departureTime,
        cancelTime: cancelTime,
      );

      expect(refund.refundPercentage, 75);
      expect(refund.refundAmount, 300000);
    });

    test('Refund < 6 jam sebelum berangkat = 0%', () {
      final departureTime = DateTime(2026, 12, 10, 18, 0);
      final cancelTime = departureTime.subtract(const Duration(hours: 5));

      final refund = BookingCalculator.calculateRefund(
        totalPaid: 400000,
        departureDateTime: departureTime,
        cancelTime: cancelTime,
      );

      expect(refund.refundPercentage, 0);
      expect(refund.refundAmount, 0);
    });
  });
}
