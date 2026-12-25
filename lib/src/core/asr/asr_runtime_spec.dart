import 'dart:ffi';

import 'asr_runtime_version.dart';

class AsrRuntimeFile {
  const AsrRuntimeFile(this.name, this.bytes, this.sha256);
  final String name;
  final int bytes;
  final String sha256;
}

class AsrRuntimeSpec {
  const AsrRuntimeSpec(
    this.package,
    this.archiveDirectory,
    this.bytes,
    this.sha256,
    this.files,
  );
  static const version = asrRuntimeVersion;
  final String package, archiveDirectory, sha256;
  final int bytes;
  final List<AsrRuntimeFile> files;
}

const downloadedAsrRuntimes = <Abi, AsrRuntimeSpec>{
  Abi.androidArm64: AsrRuntimeSpec(
    'sherpa_onnx_android_arm64',
    'android/src/main/jniLibs/arm64-v8a',
    11771323,
    '8aab5f9db91711210e61eb059ac9f15d674101f595136a96aa07fc9feab84e92',
    [
      AsrRuntimeFile(
        'libonnxruntime.so',
        22249560,
        '33847ad43bffe204699fd4a27f7f3603452a8cdaf2f9a44983a0bc31ffcf2da1',
      ),
      AsrRuntimeFile(
        'libsherpa-onnx-c-api.so',
        6729320,
        '96610fac88176275f59f54f6b5f27f8a5e1d3d0ed6c7182026b3aa70e5b63578',
      ),
    ],
  ),
  Abi.androidArm: AsrRuntimeSpec(
    'sherpa_onnx_android_armeabi',
    'android/src/main/jniLibs/armeabi-v7a',
    10560232,
    'bd7750930cfa8248eae0249ef360b93e4ca59f1f783ebb08d11205078ea9f12c',
    [
      AsrRuntimeFile(
        'libonnxruntime.so',
        15359592,
        '7a8f17a707e52e0ac3a026be319272876d9eae61f4bb19585292772d785f7744',
      ),
      AsrRuntimeFile(
        'libsherpa-onnx-c-api.so',
        4757180,
        '69210f94215e99eacbf6bbcfc3d8c95e6045d4b7984637b8606d004efd0e0d48',
      ),
    ],
  ),
  Abi.androidX64: AsrRuntimeSpec(
    'sherpa_onnx_android_x86_64',
    'android/src/main/jniLibs/x86_64',
    12818020,
    '9492bc2c14f1ad28bc338786371312ab852e0ddf9cea5f0bd21744f6d1dcca8e',
    [
      AsrRuntimeFile(
        'libonnxruntime.so',
        25581120,
        '087e84297cad64acb823c3d901d6e0cc934e91add7cdb20da802cd1c0bea5c3e',
      ),
      AsrRuntimeFile(
        'libsherpa-onnx-c-api.so',
        7394192,
        '24a85998328ff99b6e314148bb3252d4ad2bbf21f6d5ded7e31bf48cb2766fa3',
      ),
    ],
  ),
  Abi.linuxX64: AsrRuntimeSpec(
    'sherpa_onnx_linux',
    'linux/x64',
    26823786,
    '7f35e104b32975f61bb29a812d97fba4544c3de9ea82eb0403ba10299eeabe49',
    [
      AsrRuntimeFile(
        'libonnxruntime.so',
        27026609,
        '4b3607aebd1784b26b6f9b20e4bd974c7ab8287043e4d095cb7d2cb40b5e566e',
      ),
      AsrRuntimeFile(
        'libsherpa-onnx-c-api.so',
        8151816,
        'adaf7a92ef26eb14270160dded31b9426d6824b39d87828431c1fdd288a3dcd1',
      ),
    ],
  ),
  Abi.linuxArm64: AsrRuntimeSpec(
    'sherpa_onnx_linux',
    'linux/aarch64',
    26823786,
    '7f35e104b32975f61bb29a812d97fba4544c3de9ea82eb0403ba10299eeabe49',
    [
      AsrRuntimeFile(
        'libonnxruntime.so',
        34606912,
        'cfc800d4438f15e8d9017521326776ca7117d8783cb847ccccc2fc61ac4d540f',
      ),
      AsrRuntimeFile(
        'libsherpa-onnx-c-api.so',
        7431768,
        'b76ad4bdd9b01c68a1e00e1bdfe5d30c745df5474f9add44293fa8df268dca67',
      ),
    ],
  ),
  Abi.windowsX64: AsrRuntimeSpec(
    'sherpa_onnx_windows',
    'windows/x64',
    18386675,
    '775ce795b307bec27889e7776f4394fb3a89a11175e470e82be4c7aecf634683',
    [
      AsrRuntimeFile(
        'onnxruntime.dll',
        17799168,
        '7f66f939a881baf4f46a2216496798edf4a1429878b646d12674aa62f27d8a25',
      ),
      AsrRuntimeFile(
        'sherpa-onnx-c-api.dll',
        5864960,
        '71a630221b5c4e6e9c5fbcf7768d9d98f5ce8c68c894fa49793a56853e249f73',
      ),
    ],
  ),
  Abi.windowsArm64: AsrRuntimeSpec(
    'sherpa_onnx_windows',
    'windows/arm64',
    18386675,
    '775ce795b307bec27889e7776f4394fb3a89a11175e470e82be4c7aecf634683',
    [
      AsrRuntimeFile(
        'onnxruntime.dll',
        17635328,
        '968d081836cad9af537105f59e34d4997bca2ce6d78ff39d3e47660620e8a642',
      ),
      AsrRuntimeFile(
        'sherpa-onnx-c-api.dll',
        5963776,
        'b330229d52c9cd91b73ddf2f876e7df6e7e2ae857495f5010ba10816d39a6360',
      ),
    ],
  ),
};
