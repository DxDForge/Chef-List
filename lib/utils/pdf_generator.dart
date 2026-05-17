// lib/utils/pdf_generator.dart

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../models/shopping_list.dart';
import '../models/item.dart';

enum PdfAction { printPreview, shareWhatsApp, shareMessenger, shareGeneral }

class PdfGenerator {

  // ── Build PDF bytes ────────────────────────────────────────────────────────
  static Future<Uint8List> _buildPdf(ShoppingList list) async {
    final pdf      = pw.Document();
    final font     = await PdfGoogleFonts.latoRegular();
    final fontBold = await PdfGoogleFonts.latoBold();
    final fontItal = await PdfGoogleFonts.latoItalic();

    final PdfColor primary = list.type.name == 'rb'
        ? const PdfColor.fromInt(0xFFD32F2F)
        : const PdfColor.fromInt(0xFF1565C0);

    final PdfColor lightBg = list.type.name == 'rb'
        ? const PdfColor.fromInt(0xFFFFF3F3)
        : const PdfColor.fromInt(0xFFF0F4FF);

    final dateStr =
        DateFormat('dd MMM yyyy  •  hh:mm a').format(list.createdAt);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (ctx) =>
            _buildHeader(list, fontBold, font, primary, dateStr),
        footer: (ctx) => _buildFooter(font, ctx),
        build: (ctx) {
          final w = <pw.Widget>[];
          w.add(_buildSummaryBox(list, fontBold, font, primary, lightBg));
          w.add(pw.SizedBox(height: 18));
          for (final cat in list.usedCategories) {
            w.add(_buildCategorySection(
                cat, list.itemsByCategory(cat), fontBold, font, fontItal, primary));
            w.add(pw.SizedBox(height: 14));
          }
          final noted =
              list.selectedItems.where((i) => (i.note ?? '').isNotEmpty).toList();
          if (noted.isNotEmpty) {
            w.add(_buildNotesSection(noted, fontBold, font, fontItal));
          }
          return w;
        },
      ),
    );
    return pdf.save();
  }

  // ── Save to temp file, return XFile ───────────────────────────────────────
  static Future<XFile> _saveTempPdf(
      Uint8List bytes, ShoppingList list) async {
    final dir = await getTemporaryDirectory();
    final name =
        'BellaCiao_${list.type.displayName}_${DateFormat('dd-MM-yyyy').format(list.createdAt)}.pdf';
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(bytes, flush: true);
    return XFile(file.path, mimeType: 'application/pdf', name: name);
  }

  // ── Print / Preview ────────────────────────────────────────────────────────
  static Future<void> generateAndPrint(ShoppingList list) async {
    final bytes = await _buildPdf(list);
    await Printing.layoutPdf(
      onLayout: (_) async => bytes,
      name:
          'BellaCiao_${list.type.displayName}_${DateFormat('dd-MM-yyyy').format(list.createdAt)}.pdf',
    );
  }

  // ── Share to app ───────────────────────────────────────────────────────────
  static Future<void> shareToApp(
    ShoppingList list,
    PdfAction action,
    BuildContext context,
  ) async {
    final bytes  = await _buildPdf(list);
    final xFile  = await _saveTempPdf(bytes, list);

    final subject = 'Bella Ciao — ${list.title}';
    final text    =
        '🍽️ *Bella Ciao Restaurant*\n'
        '${list.type.fullName} shopping list\n'
        '📋 ${list.selectedItems.length} items  •  ${list.usedCategories.length} categories\n'
        '📅 ${DateFormat('dd MMM yyyy').format(list.createdAt)}';

    // Get anchor rect for iPad share popover
    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null
        ? box.localToGlobal(Offset.zero) & box.size
        : const Rect.fromLTWH(0, 0, 100, 100);

    switch (action) {
      case PdfAction.shareWhatsApp:
        // share_plus will open the native share sheet;
        // on Android the user can pick WhatsApp from the chooser.
        // For direct intent, we pass the MIME type so WhatsApp appears first.
        await Share.shareXFiles(
          [xFile],
          text: text,
          subject: subject,
          sharePositionOrigin: origin,
        );
        break;

      case PdfAction.shareMessenger:
        await Share.shareXFiles(
          [xFile],
          text: text,
          subject: subject,
          sharePositionOrigin: origin,
        );
        break;

      case PdfAction.shareGeneral:
      case PdfAction.printPreview:
        await Share.shareXFiles(
          [xFile],
          text: text,
          subject: subject,
          sharePositionOrigin: origin,
        );
        break;
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // PDF layout helpers
  // ══════════════════════════════════════════════════════════════════════════

  static pw.Widget _buildHeader(ShoppingList list, pw.Font bold,
      pw.Font reg, PdfColor primary, String dateStr) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 16),
      decoration: pw.BoxDecoration(
          color: primary, borderRadius: pw.BorderRadius.circular(8)),
      padding: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('BELLA CIAO',
                      style: pw.TextStyle(
                          font: bold,
                          fontSize: 20,
                          color: PdfColors.white,
                          letterSpacing: 3)),
                  pw.SizedBox(height: 4),
                  pw.Text(list.title,
                      style: pw.TextStyle(
                          font: reg, fontSize: 13, color: PdfColors.white)),
                ]),
            pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: pw.BoxDecoration(
                        color: PdfColors.white,
                        borderRadius: pw.BorderRadius.circular(20)),
                    child: pw.Text(
                      '${list.type.displayName}  —  ${list.type.fullName}',
                      style: pw.TextStyle(
                          font: bold, fontSize: 11, color: primary),
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Text(dateStr,
                      style: pw.TextStyle(
                          font: reg, fontSize: 10, color: PdfColors.white)),
                ]),
          ]),
    );
  }

  static pw.Widget _buildSummaryBox(ShoppingList list, pw.Font bold,
      pw.Font reg, PdfColor primary, PdfColor lightBg) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: lightBg,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: primary, width: 0.5),
      ),
      child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
          children: [
            _chip('Total Items', '${list.selectedItems.length}', bold, reg, primary),
            _chip('Categories', '${list.usedCategories.length}', bold, reg, primary),
            _chip('Date', DateFormat('dd MMM yyyy').format(list.createdAt),
                bold, reg, primary),
          ]),
    );
  }

  static pw.Widget _chip(String label, String value, pw.Font bold,
      pw.Font reg, PdfColor color) {
    return pw.Column(children: [
      pw.Text(value,
          style: pw.TextStyle(font: bold, fontSize: 18, color: color)),
      pw.Text(label,
          style:
              pw.TextStyle(font: reg, fontSize: 10, color: PdfColors.grey700)),
    ]);
  }

  static pw.Widget _buildCategorySection(
      ItemCategory category,
      List<ShoppingItem> items,
      pw.Font bold,
      pw.Font reg,
      pw.Font ital,
      PdfColor primary) {
    return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: pw.BoxDecoration(
                color: primary, borderRadius: pw.BorderRadius.circular(4)),
            child: pw.Text(
              '${category.emoji}  ${category.displayName.toUpperCase()}  (${items.length})',
              style: pw.TextStyle(
                  font: bold,
                  fontSize: 11,
                  color: PdfColors.white,
                  letterSpacing: 1),
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Table(
            border: pw.TableBorder(
                horizontalInside:
                    pw.BorderSide(color: PdfColors.grey300, width: 0.5)),
            columnWidths: {
              0: const pw.FixedColumnWidth(28),
              1: const pw.FlexColumnWidth(3),
              2: const pw.FlexColumnWidth(1.5),
              3: const pw.FlexColumnWidth(2),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  _cell('#', bold, isHeader: true),
                  _cell('Item Name', bold, isHeader: true),
                  _cell('Qty / Unit', bold, isHeader: true),
                  _cell('Notes', bold, isHeader: true),
                ],
              ),
              ...items.asMap().entries.map((e) {
                final i = e.key;
                final item = e.value;
                return pw.TableRow(
                  decoration: pw.BoxDecoration(
                      color: i % 2 == 0
                          ? PdfColors.white
                          : const PdfColor.fromInt(0xFFFAFAFA)),
                  children: [
                    _cell('${i + 1}', reg),
                    pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(
                          horizontal: 8, vertical: 6),
                      child: pw.Row(children: [
                        pw.Text(item.imageEmoji,
                            style: const pw.TextStyle(fontSize: 13)),
                        pw.SizedBox(width: 6),
                        pw.Expanded(
                            child: pw.Text(item.name,
                                style: pw.TextStyle(font: reg, fontSize: 11))),
                      ]),
                    ),
                    _cell('${_fmt(item.quantity)} ${item.unit}', bold,
                        color: primary),
                    _cell(item.note ?? '—', item.note != null ? ital : reg,
                        color: item.note != null
                            ? PdfColors.grey700
                            : PdfColors.grey400),
                  ],
                );
              }),
            ],
          ),
        ]);
  }

  static pw.Widget _cell(String text, pw.Font font,
      {bool isHeader = false, PdfColor? color}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: pw.Text(text,
          style: pw.TextStyle(
            font: font,
            fontSize: isHeader ? 10 : 11,
            color: color ?? (isHeader ? PdfColors.grey700 : PdfColors.black),
          )),
    );
  }

  static pw.Widget _buildNotesSection(List<ShoppingItem> items,
      pw.Font bold, pw.Font reg, pw.Font ital) {
    return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(height: 8),
          pw.Text('Special Notes',
              style: pw.TextStyle(font: bold, fontSize: 13)),
          pw.SizedBox(height: 6),
          ...items.map((item) => pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 3),
                child: pw.Row(children: [
                  pw.Text('• ${item.name}: ',
                      style: pw.TextStyle(font: bold, fontSize: 11)),
                  pw.Text(item.note!,
                      style: pw.TextStyle(
                          font: ital,
                          fontSize: 11,
                          color: PdfColors.grey700)),
                ]),
              )),
        ]);
  }

  static pw.Widget _buildFooter(pw.Font reg, pw.Context ctx) {
    return pw.Container(
      decoration: const pw.BoxDecoration(
          border:
              pw.Border(top: pw.BorderSide(color: PdfColors.grey300))),
      padding: const pw.EdgeInsets.only(top: 6),
      child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('Bella Ciao Restaurant — Shopping List',
                style: pw.TextStyle(
                    font: reg, fontSize: 9, color: PdfColors.grey500)),
            pw.Text('Page ${ctx.pageNumber} of ${ctx.pagesCount}',
                style: pw.TextStyle(
                    font: reg, fontSize: 9, color: PdfColors.grey500)),
          ]),
    );
  }

  static String _fmt(double qty) {
    if (qty == qty.toInt()) return qty.toInt().toString();
    return qty.toStringAsFixed(1);
  }
}
