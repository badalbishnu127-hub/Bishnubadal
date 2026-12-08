import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/enums.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/user_repository.dart';
import 'data/services/push_service.dart';
import 'features/session/session_providers.dart';
import 'l10n/app_localizations.dart';
import 'routing/app_router.dart';

class AmbulinkApp extends ConsumerStatefulWidget {
  const AmbulinkApp({super.key});

  @override
  ConsumerState<AmbulinkApp> createState() => _AmbulinkAppState();
}

class _AmbulinkAppState extends ConsumerState<AmbulinkApp> {
  StreamSubscription<PushTap>? _tapSub;
  String? _registeredUid;

  @override
  void initState() {
    super.initState();
    final push = ref.read(pushServiceProvider);
    push.init();
    _tapSub = push.taps.listen(_onPushTap);
  }

  @override
  void dispose() {
    _tapSub?.cancel();
    super.dispose();
  }

  void _onPushTap(PushTap tap) {
    final role = ref.read(appUserProvider).value?.role;
    final router = ref.read(routerProvider);
    final id = tap.bookingId;
    if (role == UserRole.driver) {
      router.go(Routes.driverHome);
    } else if (role == UserRole.patient && id != null) {
      router.push(Routes.tracking(id));
    } else if (tap.type == 'verification' || tap.type == 'account') {
      router.push(Routes.notifications);
    }
  }

  /// Creates the profile document once the phone is verified, and registers
  /// the device for push notifications.
  void _bootstrapSession() {
    ref.listen(authUserProvider, (prev, next) {
      final prevUid = prev?.value?.uid;
      final user = next.value;
      if (prevUid != null && user?.uid != prevUid) {
        _registeredUid = null;
      }
      if (user != null && AuthRepository.hasVerifiedPhone(user)) {
        ref.read(userRepositoryProvider).ensureUserDoc(user, language: ref.read(localeProvider).languageCode).catchError(
              (Object e) => debugPrint('ensureUserDoc failed: $e'),
            );
      }
    });
    ref.listen(appUserProvider, (_, next) {
      final u = next.value;
      if (u != null && _registeredUid != u.uid) {
        _registeredUid = u.uid;
        ref.read(pushServiceProvider).registerUser(u.uid);
        // Keep server-side notification language in sync with this device.
        final code = ref.read(localeProvider).languageCode;
        if (u.language != code) ref.read(userRepositoryProvider).setLanguage(u.uid, code).ignore();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _bootstrapSession();
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);
    return MaterialApp.router(
      title: 'AMBULINK',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
    );
  }
}
