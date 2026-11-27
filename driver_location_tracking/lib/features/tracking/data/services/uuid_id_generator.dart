import 'package:uuid/uuid.dart';

import '../../domain/repositories/id_generator.dart';

class UuidIdGenerator implements IdGenerator {
  const UuidIdGenerator();

  @override
  String newId() => const Uuid().v4();
}
