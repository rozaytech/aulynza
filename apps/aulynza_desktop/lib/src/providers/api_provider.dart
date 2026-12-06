import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_api_client/aulynza_api_client.dart';

final desktopApiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});