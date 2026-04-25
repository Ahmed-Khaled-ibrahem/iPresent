import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

int _parseDurationToSeconds(String raw) {
  int total = 0;
  final hoursMatch = RegExp(r'(\d+)h').firstMatch(raw);
  final minsMatch = RegExp(r'(\d+)m').firstMatch(raw);
  final secsMatch = RegExp(r'(\d+)s').firstMatch(raw);
  if (hoursMatch != null) total += int.parse(hoursMatch.group(1)!) * 3600;
  if (minsMatch != null) total += int.parse(minsMatch.group(1)!) * 60;
  if (secsMatch != null) total += int.parse(secsMatch.group(1)!);
  return total;
}

class MeetingAttendanceResult {
  final int meetingDurationSeconds;
  final Map<String, int> attendanceMap;

  MeetingAttendanceResult({
    required this.meetingDurationSeconds,
    required this.attendanceMap,
  });
}

Future<MeetingAttendanceResult?> pickAndParseMeetingCSV() async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['csv'],
    withData: true,
  );
  // print('#### Selected file: ${result?.files.first.path}');
  // open file using path
  // final file = File(
  //   "/data/user/0/com.example.ipresent/cache/file_picker/1777130297894/students_data.csv",
  // );
  //
  // if (!await file.exists()) {
  //   print("File not found");
  //   return null;
  // }
  //
  // final bytes = await file.readAsBytes();

  if (result == null || result.files.isEmpty) return null;
  final bytes = result.files.first.bytes;
  if (bytes == null) return null;

  // 2. Decode — Teams exports UTF-16 LE with BOM; fall back to UTF-8
  String content;
  try {
    // Strip UTF-16 LE BOM (FF FE) if present
    if (bytes.length >= 2 && bytes[0] == 0xFF && bytes[1] == 0xFE) {
      content = utf16Decode(bytes);
    } else {
      content = utf8.decode(bytes, allowMalformed: true);
    }
  } catch (_) {
    content = String.fromCharCodes(bytes);
  }

  // 3. Split into lines
  final lines = content
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .split('\n');

  // 4. Parse Meeting duration from Summary section (row with "Meeting duration")
  int meetingDurationSeconds = 0;
  for (final line in lines) {
    if (line.startsWith('Meeting duration')) {
      final parts = _splitCsvLine(line);
      if (parts.length > 1 && parts[1].trim().isNotEmpty) {
        meetingDurationSeconds = _parseDurationToSeconds(parts[1].trim());
      }
      break;
    }
  }

  // 5. Find the Participants section header and parse rows
  // Header: Name, First Join, Last Leave, In-Meeting Duration, Email, ...
  int participantHeaderIndex = -1;
  for (int i = 0; i < lines.length; i++) {
    if (lines[i].contains('In-Meeting Duration') &&
        lines[i].contains('Email')) {
      participantHeaderIndex = i;
      break;
    }
  }

  if (participantHeaderIndex == -1) return null;

  // Map email -> duration seconds  (skip rows with no email)
  final Map<String, int> emailToDuration = {};

  for (int i = participantHeaderIndex + 1; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.isEmpty) continue;

    // Stop when we hit the next numbered section (e.g. "3. In-Meeting Activities")
    if (RegExp(r'^\d+\.').hasMatch(line)) break;

    final cols = _splitCsvLine(line);
    // Columns: Name(0), First Join(1), Last Leave(2), In-Meeting Duration(3), Email(4)
    if (cols.length < 5) continue;

    final email = cols[4].trim();
    final durationRaw = cols[3].trim();

    if (email.isEmpty) continue;

    emailToDuration[email] = _parseDurationToSeconds(durationRaw);
  }

  if (emailToDuration.isEmpty) return null;

  // 6. Query Firestore — fetch profiles whose email matches
  final firestore = FirebaseFirestore.instance;
  final Map<String, int> attendanceMap = {};

  // Firestore 'in' supports up to 30 values; chunk if needed
  final emails = emailToDuration.keys.toList();
  const chunkSize = 30;

  for (int i = 0; i < emails.length; i += chunkSize) {
    final chunk = emails.sublist(
      i,
      (i + chunkSize) > emails.length ? emails.length : i + chunkSize,
    );

    final snapshot = await firestore
        .collection('profiles')
        .where('email', whereIn: chunk)
        .get();

    for (final doc in snapshot.docs) {
      final docEmail = ((doc.data())['email'] as String? ?? '').trim();
      if (emailToDuration.containsKey(docEmail)) {
        attendanceMap[doc.id] = emailToDuration[docEmail]!;
      }
    }
  }

  return MeetingAttendanceResult(
    meetingDurationSeconds: meetingDurationSeconds,
    attendanceMap: attendanceMap,
  );
}

/// Decodes a UTF-16 LE byte array (skipping the 2-byte BOM).
String utf16Decode(List<int> bytes) {
  final buffer = StringBuffer();
  // Start at 2 to skip BOM
  for (int i = 2; i + 1 < bytes.length; i += 2) {
    final codeUnit = bytes[i] | (bytes[i + 1] << 8);
    buffer.writeCharCode(codeUnit);
  }
  return buffer.toString();
}

/// Splits a single CSV line respecting quoted fields.
/// Handles: "field with, comma", regular field, "field with ""escaped"" quotes"
List<String> _splitCsvLine(String line) {
  final fields = <String>[];
  final buffer = StringBuffer();
  bool inQuotes = false;

  for (int i = 0; i < line.length; i++) {
    final ch = line[i];

    if (ch == '"') {
      // Check for escaped double-quote ("")
      if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
        buffer.write('"');
        i++; // skip the second quote
      } else {
        inQuotes = !inQuotes;
      }
    } else if (ch == ',' && !inQuotes) {
      fields.add(buffer.toString());
      buffer.clear();
    } else {
      buffer.write(ch);
    }
  }
  fields.add(buffer.toString()); // last field
  return fields;
}
