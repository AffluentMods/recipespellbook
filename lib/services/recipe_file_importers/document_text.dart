import 'package:archive/archive.dart';
import 'package:html/parser.dart' as html_parser;

import 'import_support.dart';

/// The plain text of the documents a word processor writes: a Word document
/// (.docx) and rich text (.rtf). Only the text and its line breaks are read,
/// which is all the reader of typed recipes needs.
class DocumentText {
  DocumentText._();

  static const _wordBody = 'word/document.xml';

  /// Whether [archive] is a Word document.
  static bool isWord(Archive archive) => archive.findFile(_wordBody) != null;

  /// The text of the Word document [archive], a line for each paragraph.
  /// Empty when it holds none.
  static String fromWord(Archive archive, BoundedUnzip unzip) {
    final body = archive.findFile(_wordBody);
    if (body == null) return '';
    final xml = ImportSupport.decodeText(unzip.bytesOf(body));
    final text = StringBuffer();
    // Text a reviewer deleted is in w:delText and is left out that way. A
    // text box is written twice, the second time for older programs.
    var skip = 0;
    for (final token in _wordToken.allMatches(xml)) {
      final name = token.group(2)!;
      final closes = token.group(1) == '/';
      final empty = token.group(3) == '/';
      if (name == 'mc:Fallback') {
        if (!empty) skip += closes ? -1 : 1;
      } else if (skip > 0) {
        continue;
      } else if (name == 'w:t') {
        if (closes || empty) continue;
        final end = xml.indexOf('<', token.end);
        text.write(_plain(xml.substring(token.end, end < 0 ? xml.length : end)));
      } else if (name == 'w:p' && (closes || empty)) {
        text.write('\n');
      } else if (name == 'w:br' || name == 'w:cr') {
        text.write('\n');
      } else if (name == 'w:tab' && empty) {
        text.write(' ');
      } else if (name == 'w:numPr' && !closes) {
        // An item of a list. Its number is not in the text.
        text.write('- ');
      }
    }
    return text.toString().replaceAll(RegExp(' {2,}'), ' ');
  }

  static final _wordToken = RegExp(r'<(/?)(w:t|w:p|w:br|w:cr|w:tab|w:numPr|mc:Fallback)(?=[\s/>])[^<>]*?(/?)>');

  static String _plain(String text) => text.contains('&') ? html_parser.parseFragment(text).text ?? '' : text;

  /// Whether [text] is a rich text document.
  static bool isRtf(String text) => text.trimLeft().startsWith(r'{\rtf');

  /// The text of the rich text document [rtf]. Empty when it holds none.
  static String fromRtf(String rtf) {
    final text = StringBuffer();
    // The groups that are open: whether each is skipped, and how many
    // characters stand in for a Unicode one.
    final groups = <(bool, int)>[];
    var skip = false;
    var stand = 1;
    var toSkip = 0;
    // Bytes of a character set, decoded together.
    final pending = <int>[];
    void flush() {
      if (pending.isEmpty) return;
      text.write(ImportSupport.decodeWindows1252(pending));
      pending.clear();
    }

    void write(String more) {
      flush();
      if (!skip) text.write(more);
    }

    var i = 0;
    while (i < rtf.length) {
      final char = rtf[i];
      if (char == '{') {
        flush();
        // A document nests a handful of groups. Thousands are damage.
        if (groups.length > 2000) break;
        groups.add((skip, stand));
        i++;
        continue;
      }
      if (char == '}') {
        flush();
        if (groups.isEmpty) break;
        (skip, stand) = groups.removeLast();
        toSkip = 0;
        i++;
        continue;
      }
      if (char == '\r' || char == '\n') {
        i++;
        continue;
      }
      if (char != r'\') {
        i++;
        if (toSkip > 0) {
          toSkip--;
        } else {
          write(char);
        }
        continue;
      }
      // A control: a word with a number, or a single sign.
      final word = _control.matchAsPrefix(rtf, i);
      if (word != null) {
        i = word.end;
        final name = word.group(1)!;
        final number = int.tryParse(word.group(2) ?? '');
        switch (name) {
          case 'par' || 'line' || 'row' || 'sect' || 'page':
            write('\n');
          case 'tab' || 'cell':
            write(' ');
          case 'emdash':
            write('\u2014');
          case 'endash':
            write('\u2013');
          case 'lquote' || 'rquote':
            write("'");
          case 'ldblquote' || 'rdblquote':
            write('"');
          case 'bullet':
            write('\u2022 ');
          case 'uc':
            stand = (number ?? 1).clamp(0, 8);
          case 'u':
            if (number != null) write(String.fromCharCode(number & 0xFFFF));
            toSkip = stand;
          case 'bin':
            // Raw bytes, as many as the number says.
            i += number == null || number < 0 ? 0 : number;
          default:
            if (_notText.contains(name)) skip = true;
        }
        continue;
      }
      final sign = i + 1 < rtf.length ? rtf[i + 1] : '';
      i += 2;
      if (sign == "'") {
        final byte = i + 2 <= rtf.length ? int.tryParse(rtf.substring(i, i + 2), radix: 16) : null;
        i += 2;
        if (toSkip > 0) {
          toSkip--;
        } else if (byte != null && !skip) {
          pending.add(byte);
        }
      } else if (sign == '*') {
        // A group only the program that wrote it understands.
        skip = true;
      } else if (sign == '~') {
        write(' ');
      } else if (sign == '_') {
        write('-');
      } else if (sign == '\n' || sign == '\r') {
        write('\n');
      } else if (sign == r'\' || sign == '{' || sign == '}') {
        if (toSkip > 0) {
          toSkip--;
        } else {
          write(sign);
        }
      }
    }
    flush();
    return text.toString();
  }

  static final _control = RegExp(r'\\([a-zA-Z]{1,32})(-?\d{1,10})? ?');

  /// The groups that hold something other than the text of the document.
  static const _notText = {
    'fonttbl', 'colortbl', 'stylesheet', 'listtable', 'listoverridetable', 'info', 'pict', 'object', 'header', //
    'headerl', 'headerr', 'headerf', 'footer', 'footerl', 'footerr', 'footerf', 'footnote', 'fldinst', 'themedata',
    'datastore', 'generator', 'xmlnstbl', 'rsidtbl', 'latentstyles', 'nonshppict', 'revtbl', 'filetbl', 'listtext',
    'pntext',
  };
}
