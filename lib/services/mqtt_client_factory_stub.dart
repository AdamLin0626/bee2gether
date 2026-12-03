import 'package:mqtt_client/mqtt_client.dart';

MqttClient createPlatformMqttClient(String clientId) {
  throw UnsupportedError('MQTT is not supported on this platform.');
}
