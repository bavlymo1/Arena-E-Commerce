import 'package:equatable/equatable.dart';

import '../../../../core/formatting/date_time_formatting.dart';
import '../../../../shared/seating/seat_numbers.dart';

final RegExp _isoDateSyntaxPattern = RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$');

final class SessionTime {
  SessionTime(this.value) {
    if (tryParseHourMinute(value) == null) {
      throw ArgumentError.value(value, 'time', 'Expected HH:mm');
    }
  }

  final String value;
  String get id => value.replaceAll(':', '');

  @override
  bool operator ==(Object other) =>
      other is SessionTime && value == other.value;

  @override
  int get hashCode => value.hashCode;
}

/// A calendar date without an invented booking cutoff or timezone.
void validateShowDate(String value) {
  if (!_isoDateSyntaxPattern.hasMatch(value)) {
    throw ArgumentError.value(value, 'showDate', 'Expected yyyy-MM-dd');
  }
  if (tryParseIsoDateParts(value) == null) {
    throw ArgumentError.value(value, 'showDate', 'Invalid calendar date');
  }
}

final class Session extends Equatable {
  Session({
    required this.id,
    required this.time,
    this.label,
    Iterable<int> bookedSeats = const [],
    this.lastBookingId = '',
    this.updatedAt,
  }) : bookedSeats = checkedSeats(bookedSeats) {
    if (id != time.id) {
      throw ArgumentError('Session ID must equal its HHmm time');
    }
  }

  final String id;
  final SessionTime time;
  final String? label;
  final Set<int> bookedSeats;
  final String lastBookingId;
  final DateTime? updatedAt;
  int get capacity => seatCapacity;
  int get remainingSeats => (capacity - bookedSeats.length).clamp(0, capacity);
  bool get isSoldOut => remainingSeats == 0;

  @override
  List<Object?> get props => <Object?>[
    id,
    time,
    label,
    bookedSeats,
    lastBookingId,
    updatedAt,
  ];
}
