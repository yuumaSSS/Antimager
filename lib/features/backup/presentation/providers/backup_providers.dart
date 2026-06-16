import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/backup_service.dart';

/// Exposes the [BackupService] for export/import of all on-device data.
final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(
    ref.watch(databaseProvider),
    now: ref.watch(clockProvider),
  );
});
