import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/models/vendor_access.dart';
import '../../domain/repositories/vendor_access_repository.dart';
import '../vendor_access_strings.dart';

/// Immutable states emitted by [VendorAccessCubit].
sealed class VendorAccessState extends Equatable {
  const VendorAccessState();

  @override
  List<Object?> get props => const <Object?>[];
}

/// Access verification is currently in progress.
final class AccessChecking extends VendorAccessState {
  const AccessChecking();
}

/// Device is enrolled and authorized for [vendorId].
final class AccessAllowed extends VendorAccessState {
  const AccessAllowed(this.vendorId);

  final String vendorId;

  @override
  List<Object?> get props => <Object?>[vendorId];
}

/// Device has an anonymous identity [uid] that is not yet enrolled.
final class AccessNotEnrolled extends VendorAccessState {
  const AccessNotEnrolled(this.uid);

  final String uid;

  @override
  List<Object?> get props => <Object?>[uid];
}

/// Access check failed with a safe user-facing [message].
final class AccessError extends VendorAccessState {
  const AccessError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}

/// Manages silent vendor identity verification and enrollment retry flow.
final class VendorAccessCubit extends Cubit<VendorAccessState> {
  VendorAccessCubit(this._repository, {bool autoStart = true})
    : super(const AccessChecking()) {
    if (autoStart) {
      unawaited(check());
    }
  }

  final VendorAccessRepository _repository;
  bool _inFlight = false;

  /// Checks whether this device is enrolled for vendor management.
  Future<void> check() async {
    if (_inFlight || isClosed) return;
    _inFlight = true;
    if (state is! AccessChecking) {
      emit(const AccessChecking());
    }

    try {
      final access = await _repository.check();
      if (isClosed) return;
      switch (access) {
        case VendorAllowed(:final vendorId):
          emit(AccessAllowed(vendorId));
        case VendorNotEnrolled(:final uid):
          emit(AccessNotEnrolled(uid));
      }
    } catch (_) {
      if (isClosed) return;
      emit(const AccessError(VendorAccessStrings.checkErrorMessage));
    } finally {
      _inFlight = false;
    }
  }

  /// Retries the device enrollment check.
  Future<void> retry() => check();

  @override
  Future<void> close() {
    _inFlight = false;
    return super.close();
  }
}
