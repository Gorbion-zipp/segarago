import 'package:intl/intl.dart';
import '../models/booking_model.dart';

class PriceBreakdown {
  final int adultUnitPrice;
  final int childUnitPrice;
  final int adultSubtotal;
  final int childSubtotal;
  final int oneWayTotal;
  final int roundTripGrossTotal;
  final int discountAmount;
  final int finalTotal;

  const PriceBreakdown({
    required this.adultUnitPrice,
    required this.childUnitPrice,
    required this.adultSubtotal,
    required this.childSubtotal,
    required this.oneWayTotal,
    required this.roundTripGrossTotal,
    required this.discountAmount,
    required this.finalTotal,
  });
}

class RefundResult {
  final double hoursBeforeDeparture;
  final int refundPercentage;
  final int refundAmount;

  const RefundResult({
    required this.hoursBeforeDeparture,
    required this.refundPercentage,
    required this.refundAmount,
  });
}

class BookingCalculator {
  static const int domesticAdultPrice = 200000;
  static const int foreignAdultPrice = 300000;
  static const double childDiscountRate = 0.5;
  static const double roundTripMultiplier = 0.90;

  static final NumberFormat _rupiahFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  static String formatRupiah(int amount) {
    return _rupiahFormatter.format(amount);
  }

  static PriceBreakdown calculatePrice({
    required PassengerOrigin origin,
    required int adultCount,
    required int childCount,
    required TripType tripType,
  }) {
    final int adultUnit =
        origin == PassengerOrigin.domestic ? domesticAdultPrice : foreignAdultPrice;
    final int childUnit = (adultUnit * childDiscountRate).round();

    final int adultSub = adultUnit * adultCount;
    final int childSub = childUnit * childCount;
    final int oneWay = adultSub + childSub;

    if (tripType == TripType.oneWay) {
      return PriceBreakdown(
        adultUnitPrice: adultUnit,
        childUnitPrice: childUnit,
        adultSubtotal: adultSub,
        childSubtotal: childSub,
        oneWayTotal: oneWay,
        roundTripGrossTotal: oneWay,
        discountAmount: 0,
        finalTotal: oneWay,
      );
    }

    final int gross = oneWay * 2;
    final int finalTotal = (gross * roundTripMultiplier).round();
    final int discount = gross - finalTotal;

    return PriceBreakdown(
      adultUnitPrice: adultUnit,
      childUnitPrice: childUnit,
      adultSubtotal: adultSub,
      childSubtotal: childSub,
      oneWayTotal: oneWay,
      roundTripGrossTotal: gross,
      discountAmount: discount,
      finalTotal: finalTotal,
    );
  }

  static RefundResult calculateRefund({
    required int totalPaid,
    required DateTime departureDateTime,
    required DateTime cancelTime,
  }) {
    final int diffMinutes = departureDateTime.difference(cancelTime).inMinutes;
    final double hours = diffMinutes / 60.0;

    final int percentage;
    if (hours >= 24) {
      percentage = 75;
    } else if (hours >= 6) {
      percentage = 50;
    } else {
      percentage = 0;
    }

    final int refundAmount = (totalPaid * percentage / 100).round();

    return RefundResult(
      hoursBeforeDeparture: hours,
      refundPercentage: percentage,
      refundAmount: refundAmount,
    );
  }
}
