import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:self_attendance/data/models/subject_model.dart';
import 'package:self_attendance/core/constants/app_constants.dart';

class PdfService {
  Future<File> generateAttendanceReport({
    required String studentName,
    required String studentEmail,
    required DateTime month,
    required List<SubjectStats> stats,
  }) async {
    final pdf = pw.Document();
    final monthStr = DateFormat('MMMM yyyy').format(month);

    final font = await PdfGoogleFonts.poppinsRegular();
    final fontBold = await PdfGoogleFonts.poppinsBold();
    final fontMedium = await PdfGoogleFonts.poppinsMedium();

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(base: font, bold: fontBold),
          buildBackground: (context) => pw.FullPage(
            ignoreMargins: true,
            child: pw.Container(color: const PdfColor.fromInt(0xFF05070B)),
          ),
        ),
        header: (context) => _buildHeader(
          fontBold: fontBold,
          font: font,
          monthStr: monthStr,
          studentName: studentName,
          studentEmail: studentEmail,
        ),
        footer: (context) => _buildFooter(font: font),
        build: (context) => [
          _buildStatsTable(stats: stats, fontBold: fontBold, font: font, fontMedium: fontMedium),
          pw.SizedBox(height: 30),
          _buildSummary(stats: stats, fontBold: fontBold, font: font),
        ],
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final filename = 'self_attendance_${DateFormat('MMM_yyyy').format(month)}.pdf';
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  pw.Widget _buildHeader({
    required pw.Font fontBold,
    required pw.Font font,
    required String monthStr,
    required String studentName,
    required String studentEmail,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(24),
      decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFF0D1117)),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(AppConstants.appName,
                style: pw.TextStyle(font: fontBold, fontSize: 24,
                    color: const PdfColor.fromInt(0xFF73C6FF))),
            pw.Text('Attendance Report',
                style: pw.TextStyle(font: font, fontSize: 14,
                    color: const PdfColor.fromInt(0xFF94A3B8))),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Divider(color: const PdfColor.fromInt(0xFF1E2A3A)),
        pw.SizedBox(height: 12),
        pw.Row(children: [
          pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text('Student', style: pw.TextStyle(font: font, fontSize: 10,
                color: const PdfColor.fromInt(0xFF4B5563))),
            pw.Text(studentName, style: pw.TextStyle(font: fontBold, fontSize: 16,
                color: const PdfColor.fromInt(0xFFF1F5F9))),
            pw.Text(studentEmail, style: pw.TextStyle(font: font, fontSize: 11,
                color: const PdfColor.fromInt(0xFF94A3B8))),
          ])),
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
            pw.Text('Month', style: pw.TextStyle(font: font, fontSize: 10,
                color: const PdfColor.fromInt(0xFF4B5563))),
            pw.Text(monthStr, style: pw.TextStyle(font: fontBold, fontSize: 16,
                color: const PdfColor.fromInt(0xFFF1F5F9))),
          ]),
        ]),
        pw.SizedBox(height: 8),
      ]),
    );
  }

  pw.Widget _buildStatsTable({
    required List<SubjectStats> stats,
    required pw.Font fontBold,
    required pw.Font font,
    required pw.Font fontMedium,
  }) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: const PdfColor.fromInt(0xFF1E2A3A)),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Table(
        border: pw.TableBorder.symmetric(
          inside: const pw.BorderSide(color: PdfColor.fromInt(0xFF1E2A3A), width: 0.5),
        ),
        children: [
          pw.TableRow(
            decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFF111827)),
            children: [
              _tableCell('Subject', fontBold, isHeader: true),
              _tableCell('Present', fontBold, isHeader: true),
              _tableCell('Absent', fontBold, isHeader: true),
              _tableCell('Cancelled', fontBold, isHeader: true),
              _tableCell('Attendance %', fontBold, isHeader: true),
            ],
          ),
          ...stats.asMap().entries.map((entry) {
            final i = entry.key;
            final s = entry.value;
            final pct = s.attendancePercentage;
            final pctColor = pct >= 75
                ? const PdfColor.fromInt(0xFF10B981)
                : pct >= 60
                    ? const PdfColor.fromInt(0xFFF59E0B)
                    : const PdfColor.fromInt(0xFFFF6B6B);
            return pw.TableRow(
              decoration: pw.BoxDecoration(
                color: i % 2 == 0
                    ? const PdfColor.fromInt(0xFF0D1117)
                    : const PdfColor.fromInt(0xFF111827),
              ),
              children: [
                _tableCell('${s.subject.name}\n${s.subject.code}', fontMedium),
                _tableCell('${s.presentCount}', font,
                    color: const PdfColor.fromInt(0xFF73C6FF)),
                _tableCell('${s.absentCount}', font,
                    color: const PdfColor.fromInt(0xFFFF6B6B)),
                _tableCell('${s.cancelledCount}', font,
                    color: const PdfColor.fromInt(0xFF4B5563)),
                _tableCell('${pct.toStringAsFixed(1)}%', fontBold, color: pctColor),
              ],
            );
          }),
        ],
      ),
    );
  }

  pw.Widget _tableCell(String text, pw.Font font,
      {bool isHeader = false, PdfColor? color}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: pw.Text(text,
          style: pw.TextStyle(
              font: font,
              fontSize: isHeader ? 11 : 10,
              color: color ??
                  (isHeader
                      ? const PdfColor.fromInt(0xFF73C6FF)
                      : const PdfColor.fromInt(0xFFF1F5F9)))),
    );
  }

  pw.Widget _buildSummary(
      {required List<SubjectStats> stats,
      required pw.Font fontBold,
      required pw.Font font}) {
    final totalPresent = stats.fold(0, (sum, s) => sum + s.presentCount);
    final totalAbsent = stats.fold(0, (sum, s) => sum + s.absentCount);
    final totalCancelled = stats.fold(0, (sum, s) => sum + s.cancelledCount);
    final overall = totalPresent + totalAbsent > 0
        ? (totalPresent / (totalPresent + totalAbsent)) * 100
        : 0.0;

    return pw.Container(
      padding: const pw.EdgeInsets.all(20),
      decoration: pw.BoxDecoration(
        color: const PdfColor.fromInt(0xFF0D1117),
        border: pw.Border.all(color: const PdfColor.fromInt(0xFF73C6FF)),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: [
          _summaryItem('Total Present', '$totalPresent', fontBold, font,
              const PdfColor.fromInt(0xFF73C6FF)),
          _summaryItem('Total Absent', '$totalAbsent', fontBold, font,
              const PdfColor.fromInt(0xFFFF6B6B)),
          _summaryItem('Total Cancelled', '$totalCancelled', fontBold, font,
              const PdfColor.fromInt(0xFF4B5563)),
          _summaryItem('Overall %', '${overall.toStringAsFixed(1)}%', fontBold,
              font, const PdfColor.fromInt(0xFF10B981)),
        ],
      ),
    );
  }

  pw.Widget _summaryItem(String label, String value, pw.Font fontBold,
      pw.Font font, PdfColor color) {
    return pw.Column(children: [
      pw.Text(value,
          style: pw.TextStyle(font: fontBold, fontSize: 20, color: color)),
      pw.Text(label,
          style: pw.TextStyle(font: font, fontSize: 9,
              color: const PdfColor.fromInt(0xFF94A3B8))),
    ]);
  }

  pw.Widget _buildFooter({required pw.Font font}) {
    return pw.Container(
      alignment: pw.Alignment.center,
      padding: const pw.EdgeInsets.only(top: 8),
      child: pw.Text(AppConstants.footerText,
          style: pw.TextStyle(font: font, fontSize: 9,
              color: const PdfColor.fromInt(0xFF4B5563))),
    );
  }

  Future<void> sharePdf(File pdfFile) async {
    await Printing.sharePdf(
      bytes: await pdfFile.readAsBytes(),
      filename: pdfFile.path.split('/').last,
    );
  }
}
