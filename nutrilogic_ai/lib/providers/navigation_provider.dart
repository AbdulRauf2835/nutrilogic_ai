import 'package:flutter_riverpod/flutter_riverpod.dart';

final homeTabProvider = StateProvider<int>((ref) => 0);
final selectedRecordIdProvider = StateProvider<int?>((ref) => null);
