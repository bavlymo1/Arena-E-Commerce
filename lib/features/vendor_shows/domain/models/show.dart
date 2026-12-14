import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../../../shared/seating/seat_numbers.dart';
import 'session.dart';

const int maxShowSessions = 5;
const int maxShowTitleLength = 80;
const int maxShowDescriptionLength = 1000;
const int maxShowPosterBytes = 204800;
const int maxShowBookedCount = seatCapacity * maxShowSessions;

/// Returns whether [bytes] begins with the 3-byte JPEG SOI/marker signature.
bool hasJpegHeader(Uint8List bytes) =>
    bytes.length >= 3 &&
    bytes[0] == 0xff &&
    bytes[1] == 0xd8 &&
    bytes[2] == 0xff;

final class NewShow {
  NewShow({
    required this.vendorId,
    required this.title,
    required this.description,
    required this.showDate,
    required Iterable<SessionTime> sessions,
  }) : sessions = List.unmodifiable(sessions) {
    if (vendorId.trim().isEmpty || title.trim().isEmpty) {
      throw ArgumentError('Vendor and title are required');
    }
    validateShowDate(showDate);
    if (this.sessions.isEmpty ||
        this.sessions.length > maxShowSessions ||
        this.sessions.toSet().length != this.sessions.length) {
      throw ArgumentError('Expected one to five distinct daily sessions');
    }
  }

  final String vendorId;
  final String title;
  final String description;
  final String showDate;
  final List<SessionTime> sessions;
}

enum ShowStatus { active, deleting }

final class Show extends Equatable {
  Show({
    required this.id,
    required this.vendorId,
    required this.title,
    required this.description,
    required this.showDate,
    required this.imageId,
    required this.status,
    required this.bookedCount,
    required this.lastBookingId,
    this.sessionCount,
    this.createdAt,
    this.updatedAt,
  }) {
    if ([id, vendorId, title, imageId].any((value) => value.trim().isEmpty) ||
        imageId != id ||
        bookedCount < 0 ||
        bookedCount > maxShowBookedCount) {
      throw ArgumentError('Invalid show identity, image or seat total');
    }
    validateShowDate(showDate);
  }

  final String id;
  final String vendorId;
  final String title;
  final String description;
  final String showDate;
  final String imageId;
  final ShowStatus status;
  final int bookedCount;
  final String lastBookingId;
  final int? sessionCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  String get titleSearch => title.toLowerCase();

  /// The current contract has no image-only revision. Poster writers must also
  /// update show metadata; repository implementations own internal cache races.
  Object get posterRevision =>
      (imageId, createdAt, updatedAt, title, description, showDate);

  static int compareNewestFirst(Show a, Show b) {
    final aCreated = a.createdAt;
    final bCreated = b.createdAt;
    if (aCreated == null && bCreated == null) return 0;
    if (aCreated == null) return 1;
    if (bCreated == null) return -1;
    return bCreated.compareTo(aCreated);
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    vendorId,
    title,
    description,
    showDate,
    imageId,
    status,
    bookedCount,
    lastBookingId,
    sessionCount,
    createdAt,
    updatedAt,
  ];
}
