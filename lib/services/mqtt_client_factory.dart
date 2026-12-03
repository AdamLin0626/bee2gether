import 'package:mqtt_client/mqtt_client.dart';

import 'mqtt_client_factory_stub.dart'
    if (dart.library.io) 'mqtt_client_factory_io.dart'
    if (dart.library.html) 'mqtt_client_factory_web.dart' as platform;

MqttClient createPlatformMqttClient(String clientId) =>
    platform.createPlatformMqttClient(clientId);
