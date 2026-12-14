import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../features/vendor_access/presentation/cubit/vendor_access_cubit.dart';
import '../../features/vendor_access/presentation/screens/vendor_access_gate.dart';
import '../../features/vendor_notifications/presentation/cubit/vendor_notifications_cubit.dart';
import '../../features/vendor_shows/presentation/cubit/show_form_cubit.dart';
import '../../features/vendor_shows/presentation/cubit/vendor_show_details_cubit.dart';
import '../../features/vendor_shows/presentation/cubit/vendor_shows_cubit.dart';
import '../di/vendor_registration.dart';
import '../router/vendor_router.dart';
import '../startup/arena_pass_app.dart';
import '../theme/app_theme.dart';

ArenaPassApp createVendorApp() =>
    ArenaPassApp(services: createVendorServices());

/// Root owner for enrolled Vendor access gating, notifications, and routing.
class VendorEnrolledApp extends StatefulWidget {
  const VendorEnrolledApp({required this.services, this.banner, super.key});

  final GetIt services;
  final String? banner;

  @override
  State<VendorEnrolledApp> createState() => _VendorEnrolledAppState();
}

class _VendorEnrolledAppState extends State<VendorEnrolledApp> {
  @override
  void dispose() {
    unawaited(widget.services.reset());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<VendorAccessCubit>(
      create: (_) => widget.services<VendorAccessCubit>(),
      child: VendorAccessGate(
        blockedShellBuilder: (_, child) => MaterialApp(
          title: 'ArenaPass Vendor',
          theme: buildAppTheme(),
          darkTheme: buildAppTheme(brightness: Brightness.dark),
          debugShowCheckedModeBanner: false,
          home: child,
        ),
        builder: (_, accessState) => BlocProvider<VendorNotificationsCubit>(
          key: ValueKey<String>(accessState.vendorId),
          create: (_) => widget.services<VendorNotificationsCubit>(
            param1: accessState.vendorId,
          ),
          child: VendorJourneyApp(
            key: ValueKey<String>('vendor-journey-${accessState.vendorId}'),
            title: 'ArenaPass Vendor',
            banner: widget.banner,
            hasUpdates: true,
            createShowsCubit: () =>
                widget.services<VendorShowsCubit>(param1: accessState.vendorId),
            createShowFormCubit: () =>
                widget.services<ShowFormCubit>(param1: accessState.vendorId),
            createDetailsCubit: (showId) =>
                widget.services<VendorShowDetailsCubit>(
                  param1: accessState.vendorId,
                  param2: showId,
                ),
          ),
        ),
      ),
    );
  }
}

/// Shared vendor MaterialApp shell; root owners manage DI container disposal.
class VendorJourneyApp extends StatefulWidget {
  const VendorJourneyApp({
    required this.createShowsCubit,
    required this.createDetailsCubit,
    this.createShowFormCubit,
    this.hasUpdates = false,
    this.title = 'ArenaPass Vendor',
    this.banner,
    super.key,
  });

  final VendorShowsCubit Function() createShowsCubit;
  final VendorShowDetailsCubit Function(String showId) createDetailsCubit;
  final ShowFormCubit Function()? createShowFormCubit;
  final bool hasUpdates;
  final String title;
  final String? banner;

  @override
  State<VendorJourneyApp> createState() => _VendorJourneyAppState();
}

class _VendorJourneyAppState extends State<VendorJourneyApp> {
  late final router = createVendorRouter(
    createShowsCubit: widget.createShowsCubit,
    createDetailsCubit: widget.createDetailsCubit,
    createShowFormCubit: widget.createShowFormCubit,
    hasUpdates: widget.hasUpdates,
  );

  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bannerText = widget.banner;
    return MaterialApp.router(
      title: widget.title,
      theme: buildAppTheme(),
      darkTheme: buildAppTheme(brightness: Brightness.dark),
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      builder: bannerText == null
          ? null
          : (context, child) => wrapWithEnvironmentBanner(
              context,
              banner: bannerText,
              child: child!,
            ),
    );
  }
}
