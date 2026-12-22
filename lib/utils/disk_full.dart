/// Whether [error] says that there is no space left, from a file or from the
/// database. By its number where there is one: the text comes in the
/// language of the system.
bool isDiskFull(Object error) {
  final text = error.toString().toLowerCase();
  // ENOSPC and EDQUOT; ERROR_HANDLE_DISK_FULL and ERROR_DISK_FULL on Windows.
  return RegExp(r'errno = (28|39|69|112|122)\b').hasMatch(text) ||
      text.contains('disk is full') ||
      text.contains('no space left') ||
      text.contains('sqlite_full');
}
