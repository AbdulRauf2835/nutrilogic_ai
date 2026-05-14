import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/bmi_record_model.dart';
import 'database_provider.dart';

final historyProvider = FutureProvider<List<BmiRecord>>((ref) async {
  final repository = ref.watch(databaseProvider);
  return repository.getAllBmiRecords();
});
