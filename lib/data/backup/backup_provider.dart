import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:save_links/data/backup/backup_service.dart';
import 'package:save_links/data/database/database_provider.dart';

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(ref.watch(appDatabaseProvider));
});
