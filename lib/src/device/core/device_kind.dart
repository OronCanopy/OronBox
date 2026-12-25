enum DeviceKind { xiaomi, zepp, oplus }

String deviceKindLabel(DeviceKind kind) {
  return switch (kind) {
    DeviceKind.xiaomi => 'Xiaomi / Mi Wear',
    DeviceKind.zepp => 'ZeppOS',
    DeviceKind.oplus => 'OPPO',
  };
}

DeviceKind? deviceKindFromString(String value) {
  return switch (value.toLowerCase()) {
    'xiaomi' ||
    'xiaomi-ble-v1' ||
    'xiaomi-spp-v1' ||
    'miwear' ||
    'mi wear' => DeviceKind.xiaomi,
    'zepp' || 'zeppos' => DeviceKind.zepp,
    'oplus' => DeviceKind.oplus,
    _ => null,
  };
}
