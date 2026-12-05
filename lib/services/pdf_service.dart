import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../data/catalog.dart';
import '../models/models.dart';
import '../data/community.dart';
import 'cost_sheet.dart';
import 'india_intel.dart';
import 'itinerary.dart';

class PdfService {
  static String fileName(TripPlan t) {
    String clean(String s) => s.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
    return '${clean(t.from)}_to_${clean(t.to)}_TripBro_Plan.pdf';
  }

  /// Builds the itinerary and saves it under Documents/TripBro for offline access.
  static Future<File> build(TripPlan trip, {String travellerName = ''}) async {
    final dest = Catalog.destinationByName(trip.to);
    final cost = CostSheet.of(trip);
    final df = DateFormat('EEE, d MMM yyyy');
    final doc = pw.Document();

    final spots = dest?.spots.where((s) => trip.spotIds.contains(s.id)).toList() ?? [];
    final stay = dest?.stays.where((s) => s.id == trip.stayId).firstOrNull;
    final rental = dest?.rentals.where((r) => r.name == trip.rentalName).firstOrNull;
    final gig = Community.volunteers.where((g) => g.id == trip.volunteerGigId).firstOrNull;
    final trainNote = IndiaIntel.trainWindowNote(trip);
    final days = Itinerary.of(trip);
    final dayFmt = DateFormat('EEE, d MMM');

    pw.Widget h(String t) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 14, bottom: 4),
          child: pw.Text(t, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#0F2744'))),
        );
    pw.Widget b(String t) => pw.Padding(padding: const pw.EdgeInsets.only(bottom: 2), child: pw.Text('• $t'));

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (_) => [
          pw.Text('TripBro', style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#E07A5F'))),
          pw.Text('Tickets, Stays & Trails — Sorted by Bro.', style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 12),
          pw.Text('${trip.from} to ${trip.to}', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
          pw.Text('${df.format(trip.start)} - ${df.format(trip.end)}  |  ${trip.mode.label}  |  ${trip.groupSize} traveller(s)'),
          if (travellerName.isNotEmpty) pw.Text('Prepared for $travellerName'),
          h('Transit'),
          b('${trip.mode.label} - approx. ${cost.distanceKm.round()} km each way'),
          if (trainNote != null) b(trainNote),
          if (trip.pnr != null && trip.pnr!.isNotEmpty) b('PNR: ${trip.pnr}'),
          h('Day-wise plan'),
          for (final day in days) ...[
            b('Day ${day.dayNumber} (${dayFmt.format(day.date)}): ${day.note}'),
            for (final s in day.spots) b('  ${s.name} (${s.feeLabel})'),
          ],
          h('Places to visit'),
          if (spots.isEmpty) b('No spots selected'),
          for (final s in spots) b('${s.name} (${s.feeLabel})${s.groundRule != null ? ' - ${s.groundRule}' : ''}'),
          h('Stay'),
          if (gig != null)
            b('Bro Impact: ${gig.host} (${gig.skill}) - stay covered')
          else
            b(stay == null ? 'Not selected' : '${stay.name}, ${stay.area} - Rs ${stay.pricePerNight}/night'),
          if (trip.budgetCap != null) b('Budget cap: Rs ${trip.budgetCap}'),
          if (trip.lookingForBuddies) b('Open to Bro Circle travel buddies'),
          h('Food'),
          if (dest != null) for (final f in dest.food) b('${f.meal}: ${f.name} - ${f.where} (~Rs ${f.approxCost})'),
          h('Getting around'),
          b(rental == null ? (dest?.localTransit ?? 'Local transport') : '${rental.name} (${rental.type}) - Rs ${rental.daily}/day'),
          if (dest != null && dest.permits.isNotEmpty) ...[
            h('Permits & gate timings'),
            for (final p in dest.permits) b(p),
          ],
          if (dest != null && dest.packing.isNotEmpty) ...[
            h('Packing list'),
            for (final item in dest.packing) b(item),
          ],
          h('Cost estimate (indicative)'),
          b('Transit (round trip): Rs ${cost.transit}'),
          b('Stay: Rs ${cost.stay}'),
          b('Entry fees: Rs ${cost.spots}'),
          b('Food: Rs ${cost.food}'),
          b('Local rental: Rs ${cost.rental}'),
          pw.SizedBox(height: 4),
          pw.Text('Total: Rs ${cost.total}   |   Bro Share (${trip.groupSize}): Rs ${cost.perPerson} per person',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          h('Emergency numbers'),
          for (final e in IndiaIntel.emergency) b('${e.label}: ${e.number}'),
          pw.SizedBox(height: 12),
          pw.Text('TripBro does not book tickets or stays. Prices are estimates; confirm on the booking site.',
              style: const pw.TextStyle(fontSize: 8)),
        ],
      ),
    );

    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/TripBro');
    if (!await dir.exists()) await dir.create(recursive: true);
    final file = File('${dir.path}/${fileName(trip)}');
    await file.writeAsBytes(await doc.save());
    return file;
  }

  static Future<void> share(TripPlan trip, {String travellerName = ''}) async {
    final file = await build(trip, travellerName: travellerName);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        text: 'My ${trip.from} to ${trip.to} trip plan — made with TripBro 🚌',
      ),
    );
  }
}
