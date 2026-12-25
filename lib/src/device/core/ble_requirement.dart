class BleRequiredCharacteristic {
  const BleRequiredCharacteristic({
    required this.serviceUuid,
    required this.characteristicUuid,
    this.label,
    this.notificationDescriptorUuid,
  });

  final String serviceUuid;
  final String characteristicUuid;
  final String? label;
  final String? notificationDescriptorUuid;
}

const xiaomiBleServiceUuid = '0000fe95-0000-1000-8000-00805f9b34fb';
const xiaomiBleRecvCharUuid = '0000005e-0000-1000-8000-00805f9b34fb';
const xiaomiBleSentCharUuid = '0000005f-0000-1000-8000-00805f9b34fb';

const xiaomiRequiredBleCharacteristics = <BleRequiredCharacteristic>[
  BleRequiredCharacteristic(
    serviceUuid: xiaomiBleServiceUuid,
    characteristicUuid: xiaomiBleRecvCharUuid,
    label: 'xiaomi recv',
  ),
  BleRequiredCharacteristic(
    serviceUuid: xiaomiBleServiceUuid,
    characteristicUuid: xiaomiBleSentCharUuid,
    label: 'xiaomi sent',
  ),
];

const xiaomiBleV1CommandRead = BleRequiredCharacteristic(
  serviceUuid: xiaomiBleServiceUuid,
  characteristicUuid: '00000051-0000-1000-8000-00805f9b34fb',
);
const xiaomiBleV1CommandWrite = BleRequiredCharacteristic(
  serviceUuid: xiaomiBleServiceUuid,
  characteristicUuid: '00000052-0000-1000-8000-00805f9b34fb',
);
const xiaomiBleV1Activity = BleRequiredCharacteristic(
  serviceUuid: xiaomiBleServiceUuid,
  characteristicUuid: '00000053-0000-1000-8000-00805f9b34fb',
);
const xiaomiBleV1Upload = BleRequiredCharacteristic(
  serviceUuid: xiaomiBleServiceUuid,
  characteristicUuid: '00000055-0000-1000-8000-00805f9b34fb',
);
const xiaomiBleV1RequiredCharacteristics = [
  xiaomiBleV1CommandRead,
  xiaomiBleV1CommandWrite,
  xiaomiBleV1Activity,
  xiaomiBleV1Upload,
];
