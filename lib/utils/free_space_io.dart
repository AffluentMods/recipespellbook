import 'dart:ffi';
import 'dart:io';

/// Free bytes for this user where [folder] is; null when that is not known.
Future<int?> desktopFreeSpace(String folder) async {
  if (Platform.isWindows) return _windowsFreeSpace(folder);
  final result = await Process.run('df', ['-Pk', folder]);
  // Blocks of 1024: all, used, free, then the share in use.
  final m = RegExp(r'\s\d+\s+\d+\s+(\d+)\s+\d+%').firstMatch('${result.stdout}');
  return m == null ? null : int.parse(m.group(1)!) * 1024;
}

int? _windowsFreeSpace(String folder) {
  final kernel = DynamicLibrary.open('kernel32.dll');
  final alloc = kernel.lookupFunction<Pointer<Void> Function(Uint32, IntPtr), Pointer<Void> Function(int, int)>('LocalAlloc');
  final free = kernel.lookupFunction<Pointer<Void> Function(Pointer<Void>), Pointer<Void> Function(Pointer<Void>)>('LocalFree');
  final ask = kernel.lookupFunction<
      Int32 Function(Pointer<Uint16>, Pointer<Uint64>, Pointer<Uint64>, Pointer<Uint64>),
      int Function(Pointer<Uint16>, Pointer<Uint64>, Pointer<Uint64>, Pointer<Uint64>)>('GetDiskFreeSpaceExW');
  final units = folder.codeUnits;
  // The number asked for, then the path; all zero to start with.
  final block = alloc(0x40, 8 + (units.length + 1) * 2);
  if (block == nullptr) return null;
  try {
    final bytes = block.cast<Uint64>();
    final path = Pointer<Uint16>.fromAddress(block.address + 8);
    for (var i = 0; i < units.length; i++) {
      path[i] = units[i];
    }
    return ask(path, bytes, nullptr, nullptr) == 0 ? null : bytes.value;
  } finally {
    free(block);
  }
}
