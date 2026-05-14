import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/database_repository.dart';

final databaseProvider = Provider<DatabaseRepository>((ref) {
  return DatabaseRepository();
});
