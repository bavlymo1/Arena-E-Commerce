import 'package:equatable/equatable.dart';

import '../../../../shared/seating/seat_numbers.dart';
import '../../../vendor_shows/domain/models/session.dart';

final class Booking {
  Booking({
    required this.request,
    required this.showTitle,
    required this.showDate,
    required this.slotTime,
    required this.vendorId,
    required this.createdAt,
  }) {
    if (showTitle.trim().isEmpty || vendorId.trim().isEmpty) {
      throw ArgumentError('Booking show title and vendor are required');
    }
    validateShowDate(showDate);
    if (request.sessionId != slotTime.id) {
      throw ArgumentError('Booking session and time must agree');
    }
  }

  final BookingRequest request;
  final String showTitle;
  final String showDate;
  final SessionTime slotTime;
  final String vendorId;
  final DateTime createdAt;
  String get status => 'confirmed';
}

final class BookingRequest extends Equatable {
  BookingRequest({
    required this.bookingId,
    required this.customerUid,
    required this.showId,
    required this.sessionId,
    required Iterable<int> seats,
  }) : seats = checkedSeats(seats, allowEmpty: false) {
    if ([
      bookingId,
      customerUid,
      showId,
      sessionId,
    ].any((value) => value.trim().isEmpty)) {
      throw ArgumentError('Booking identity and context are required');
    }
  }

  /// Generated once by the caller before the transaction; retained if uncertain.
  final String bookingId;
  final String customerUid;
  final String showId;
  final String sessionId;
  final Set<int> seats;

  @override
  List<Object?> get props => <Object?>[
    bookingId,
    customerUid,
    showId,
    sessionId,
    seats,
  ];
}

sealed class BookingResult {
  const BookingResult(this.request);
  final BookingRequest request;
}

/// Only a committed transaction or authoritative recovery can produce success.
final class BookingConfirmed extends BookingResult {
  const BookingConfirmed(super.request);
}

final class BookingConflict extends BookingResult {
  BookingConflict(super.request, Iterable<int> conflictSeats)
    : conflictSeats = checkedSeats(conflictSeats, allowEmpty: false) {
    if (!request.seats.containsAll(this.conflictSeats)) {
      throw ArgumentError('Conflict seats must belong to the request');
    }
  }

  final Set<int> conflictSeats;
}

final class BookingUnavailable extends BookingResult {
  const BookingUnavailable(super.request);
}

/// A definitive refusal, never an ambiguous network/permission/cache response.
final class BookingRejected extends BookingResult {
  const BookingRejected(super.request, {required this.reason});
  final String reason;
}

final class BookingUnconfirmed extends BookingResult {
  const BookingUnconfirmed(super.request, {required this.reason});
  final String reason;
}

sealed class BookingRecovery {
  BookingRecovery({required this.bookingId, required this.customerUid}) {
    if (bookingId.trim().isEmpty || customerUid.trim().isEmpty) {
      throw ArgumentError('Recovery reference and original UID are required');
    }
  }

  final String bookingId;
  final String customerUid;
}

final class RecoveryConfirmed extends BookingRecovery {
  RecoveryConfirmed({
    required super.bookingId,
    required super.customerUid,
    required this.booking,
  }) {
    if (booking.request.bookingId != bookingId ||
        booking.request.customerUid != customerUid) {
      throw ArgumentError('Recovery cannot confirm another reference or owner');
    }
  }

  final Booking booking;
}

final class RecoveryAuthoritativelyAbsent extends BookingRecovery {
  RecoveryAuthoritativelyAbsent({
    required super.bookingId,
    required super.customerUid,
  });
}

final class RecoveryUnresolved extends BookingRecovery {
  RecoveryUnresolved({
    required super.bookingId,
    required super.customerUid,
    required this.reason,
  });

  final String reason;
}
