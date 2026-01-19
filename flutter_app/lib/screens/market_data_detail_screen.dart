import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/market_data_model.dart';
import '../utils/constants.dart';

class MarketDataDetailScreen extends StatelessWidget {
  final MarketData data;

  const MarketDataDetailScreen({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final percentFormat = NumberFormat('+0.00;-0.00');
    final volumeFormat = NumberFormat.compactCurrency(
      symbol: '\$',
      decimalDigits: 2,
    );
    final changeColor = data.isPositive ? Colors.green : Colors.red;
    final updatedText = data.lastUpdated == null
        ? AppStrings.loading
        : DateFormat('MMM d, HH:mm').format(data.lastUpdated!.toLocal());

    return Scaffold(
      appBar: AppBar(
        title: Text('${data.symbol} ${AppStrings.detailTitle}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.symbol,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        data.isPositive
                            ? Icons.trending_up
                            : Icons.trending_down,
                        color: changeColor,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        currencyFormat.format(data.price),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${percentFormat.format(data.changePercent24h)}%',
                    style: TextStyle(
                      color: changeColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _detailTile(
            context,
            AppStrings.price,
            currencyFormat.format(data.price),
          ),
          _detailTile(
            context,
            AppStrings.change24h,
            currencyFormat.format(data.change24h),
            valueColor: changeColor,
          ),
          _detailTile(
            context,
            AppStrings.percentChange,
            '${percentFormat.format(data.changePercent24h)}%',
            valueColor: changeColor,
          ),
          _detailTile(
            context,
            AppStrings.volume,
            volumeFormat.format(data.volume),
          ),
          _detailTile(
            context,
            AppStrings.lastUpdated,
            updatedText,
          ),
        ],
      ),
    );
  }

  Widget _detailTile(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(label),
        trailing: Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ),
    );
  }
}
