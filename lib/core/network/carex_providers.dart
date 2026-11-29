import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../server/mock_carex_server.dart';
import 'carex_api_client.dart';

final mockCarexServerProvider = Provider<MockCarexServer>(
  (ref) => MockCarexServer(),
);

final carexApiClientProvider = Provider<CarexApiClient>(
  (ref) => MockCarexApiClient(server: ref.watch(mockCarexServerProvider)),
);
