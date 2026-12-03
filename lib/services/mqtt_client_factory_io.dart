import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

MqttClient createPlatformMqttClient(String clientId) {
  final client = MqttServerClient.withPort(
    'broker.hivemq.com',
    clientId,
    8883,
  )..secure = true;
  return client;
}
