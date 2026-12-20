import 'package:hive_flutter/hive_flutter.dart';

import 'lead_local_store.dart';

class StorageBootstrap {
  static Future<LeadLocalStore> initialize() async {
    await Hive.initFlutter();
    final leads = await Hive.openBox<dynamic>(LeadLocalStore.leadsBoxName);
    final queue = await Hive.openBox<dynamic>(LeadLocalStore.queueBoxName);
    return LeadLocalStore(leads: leads, queue: queue);
  }
}
