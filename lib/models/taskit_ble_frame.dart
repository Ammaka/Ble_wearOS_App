
class TaskitBleFrame{
final int frameVersion;
/// Unit of measurement: 0x00 = unitless, 0x48 = Volt, 0x55 = °C
final int unitId;
final int hardwareId;
final int frameType;
final String macAddress;
final String name;
final num value;

const TaskitBleFrame({
  required this.frameVersion,
  required this.unitId,
  required this.hardwareId,
  required this.frameType,
  required this.macAddress,
  required this.name,
  required this.value});

String get unitLabel{
  switch (unitId){
    case 0x00:
      return ' ';
    case 0x37:
      return '°C';
    case 0x48:
      return 'v';
    case 0x8F:
      return 'mA';
    default:
      return ' ';
  }

}
}