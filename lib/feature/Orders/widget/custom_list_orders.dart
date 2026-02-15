import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pallon_lastversion/Core/Utils/manager_fonts.dart';

import '../../../models/req_data_model.dart';
import 'order_progress_circle.dart';

final Map<String, String> _creatorNameCache = {};
final Map<String, Future<String>> _creatorNameFutureCache = {};

Future<String> _getCreatorName(ReqDataModel req) async {
  final name = (req.createname ?? '').trim();
  final uid = (req.createby).trim();

  if (name.isNotEmpty) {
    if (uid.isNotEmpty) _creatorNameCache[uid] = name;
    return name;
  }

  if (uid.isEmpty) return "-";

  final cached = _creatorNameCache[uid];
  if (cached != null && cached.trim().isNotEmpty) return cached;

  final cachedFuture = _creatorNameFutureCache[uid];
  if (cachedFuture != null) return cachedFuture;

  final future = FirebaseFirestore.instance
      .collection('user')
      .doc(uid)
      .get()
      .then((doc) {
    final data = doc.data() ?? {};
    final resolved = (data['name'] ?? '').toString().trim();
    if (resolved.isNotEmpty) _creatorNameCache[uid] = resolved;
    return resolved.isNotEmpty ? resolved : "-";
  }).catchError((_) => "-");

  _creatorNameFutureCache[uid] = future;
  return future;
}

Widget CustomListOrders(BuildContext context, List<ReqDataModel> lists) {
  final screenHeight = MediaQuery.of(context).size.height;
  final screenWidth = MediaQuery.of(context).size.width;

  TextStyle titleStyle = TextStyle(
    fontFamily: ManagerFontFamily.fontFamily,
    fontSize: screenWidth * 0.045,
    fontWeight: FontWeight.bold,
    color: const Color(0xFF000000),
  );

  TextStyle labelStyle = TextStyle(
    fontFamily: ManagerFontFamily.fontFamily,
    fontSize: screenWidth * 0.035,
    color: Colors.grey[600],
  );

  TextStyle valueStyle = TextStyle(
    fontFamily: ManagerFontFamily.fontFamily,
    fontSize: screenWidth * 0.037,
    color: const Color(0xFF111111),
    fontWeight: FontWeight.w600,
  );

  double _safeDouble(String? s) => double.tryParse((s ?? "").trim()) ?? 0.0;
  double clampPercent(double v) => v.isNaN ? 0.0 : v.clamp(0.0, 100.0).toDouble();

  double _progressFromTask(ReqDataModel req) {
    final task = (req.task ?? "").toLowerCase().trim();

    if (task == "designer") return 0.0;
    if (task == "vendor") return 0.35;
    if (task == "driver") return 0.7;
    if (task == "finish") return 1.0;

    final dep = _safeDouble(req.deposite);
    final tot = _safeDouble(req.total);
    if (tot <= 0) return 0.0;
    return dep / tot;
  }

  DateTime? _parseDateValue(dynamic raw) {
    if (raw == null) return null;
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is num) {
      return DateTime.fromMillisecondsSinceEpoch(raw.toInt());
    }

    final value = raw.toString().trim();
    if (value.isEmpty) return null;

    try {
      return DateTime.parse(value);
    } catch (_) {}

    for (final fmt in [
      DateFormat('yyyy/MM/dd'),
      DateFormat('yyyy-MM-dd'),
      DateFormat('dd/MM/yyyy'),
      DateFormat('MM/dd/yyyy'),
    ]) {
      try {
        return fmt.parseLoose(value);
      } catch (_) {}
    }

    return null;
  }

  String _formatDateText(dynamic raw) {
    final parsed = _parseDateValue(raw);
    final rawText = raw?.toString().trim() ?? "";
    if (parsed == null) return rawText.isEmpty ? "-" : rawText;
    final locale = Get.locale?.languageCode ?? Intl.getCurrentLocale();
    return DateFormat.yMMMd(locale).format(parsed);
  }

  Widget infoLine({required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: labelStyle),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value,
              style: valueStyle.copyWith(fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  if (lists.isEmpty) {
    return Center(child: Text('No items found.'.tr));
  }

  return ListView.builder(
    padding: const EdgeInsets.symmetric(vertical: 8),
    itemCount: lists.length,
    itemBuilder: (context, index) {
      final req = lists[index];
      final creatorNameFuture = _getCreatorName(req);

      double progress = _progressFromTask(req);
      progress = progress.clamp(0.0, 1.0);

      final remainingFees = _safeDouble(req.fees);
      final percent = clampPercent(progress * 100.0);
      final progressColor = (percent >= 100.0 || remainingFees <= 0.0)
          ? const Color(0xFF07933E)
          : const Color(0xFFCE232B);

      final jobNoText = (req.jobOrderNumber ?? "").trim().isEmpty
          ? "-"
          : (req.jobOrderNumber ?? "").trim();

      return InkWell(
        onTap: () {
          Get.toNamed(
            '/order-details',
            arguments: {'orderId': req.doc},
          );
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.grey.withOpacity(0.15)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 52,
                    margin: const EdgeInsets.only(right: 12, top: 2),
                    decoration: BoxDecoration(
                      color: progressColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          req.name,
                          style: titleStyle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        FutureBuilder<String>(
                          future: creatorNameFuture,
                          builder: (context, snapshot) {
                            final name =
                                snapshot.data ?? req.createname ?? req.createby;
                            return infoLine(
                              label: "Created By".tr,
                              value: name.isEmpty ? "-" : name,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _formatDateText(req.createdAt),
                        style: labelStyle,
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF07933E).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          req.status.tr,
                          style: valueStyle.copyWith(
                              color: const Color(0xFF07933E)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      OrderProgressCircle(
                        percent: percent,
                        size: 64,
                        strokeWidth: 6,
                        progressColor: progressColor,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              infoLine(label: "Branch".tr, value: req.branch),
              infoLine(label: "Payment Method".tr, value: req.typebank),
              infoLine(label: "Job Order #".tr, value: jobNoText),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: infoLine(
                      label: "Total".tr,
                      value: req.total,
                    ),
                  ),
                  Expanded(
                    child: infoLine(
                      label: "Deposit".tr,
                      value: req.deposite,
                    ),
                  ),
                  Expanded(
                    child: infoLine(
                      label: "Remaining Fees".tr,
                      value: req.fees,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
