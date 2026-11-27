import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/product/controller/partner_affiliates_controller.dart';
import 'package:ultimate_salon_owner_flutter/app/util/theme.dart';

class PartnerAffiliatesScreen extends StatelessWidget {
  const PartnerAffiliatesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PartnerAffiliatesController>(
      builder: (value) {
        return Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            backgroundColor: ThemeProvider.appColor,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            title: Text(
              'Affiliate Market'.tr,
              style: const TextStyle(
                fontFamily: 'semibold',
                color: Colors.white,
                fontSize: 18,
              ),
            ),
          ),
          body: !value.apiCalled
              ? const Center(
                  child: CircularProgressIndicator(color: ThemeProvider.appColor),
                )
              : RefreshIndicator(
                  color: ThemeProvider.appColor,
                  onRefresh: value.load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _summary(value),
                      const SizedBox(height: 16),
                      if (value.enabledProducts.isNotEmpty) ...[
                        Text(
                          'Live products'.tr,
                          style: const TextStyle(
                              fontFamily: 'bold', fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        ...value.enabledProducts.map(_productTile),
                        const SizedBox(height: 16),
                      ],
                      Text(
                        'Joiners'.tr,
                        style: const TextStyle(fontFamily: 'bold', fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      if (value.affiliates.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Text(
                            value.errorMessage ?? 'No affiliates have joined yet.'.tr,
                            style: TextStyle(
                                fontFamily: 'regular', color: Colors.grey[600]),
                          ),
                        )
                      else
                        ...value.affiliates.map((row) => _joinerCard(value, row)),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _summary(PartnerAffiliatesController value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ThemeProvider.appColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total commission'.tr,
            style: const TextStyle(fontFamily: 'regular', color: Colors.white70),
          ),
          const SizedBox(height: 4),
          Text(
            value.money(value.totalCommission),
            style: const TextStyle(
              fontFamily: 'bold',
              color: Colors.white,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${value.affiliates.length} ${'joiners'.tr}',
            style: const TextStyle(fontFamily: 'regular', color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _productTile(Map<String, dynamic> row) {
    final name = (row['name'] ?? 'Product').toString();
    final percent = row['affiliate_percent'] ?? row['percent'] ?? 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(name, style: const TextStyle(fontFamily: 'medium')),
          ),
          Text(
            '$percent%',
            style: const TextStyle(
              fontFamily: 'bold',
              color: ThemeProvider.appColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _joinerCard(
      PartnerAffiliatesController value, PartnerAffiliateRow row) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(row.name,
              style: const TextStyle(fontFamily: 'semibold', fontSize: 16)),
          if (row.mobile.isNotEmpty)
            Text(row.mobile,
                style: TextStyle(fontFamily: 'regular', color: Colors.grey[600])),
          if (row.product.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(row.product, style: const TextStyle(fontFamily: 'medium')),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _chip('Code ${row.couponCode.isEmpty ? '-' : row.couponCode}'),
              _chip('${'Orders'.tr} ${row.ordersCount}'),
              _chip(value.money(row.commission)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: const TextStyle(fontFamily: 'regular', fontSize: 12)),
    );
  }
}
