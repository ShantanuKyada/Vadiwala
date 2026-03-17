import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'Food_Order_Screen.dart';
import 'Food_Item_Screen.dart';
import 'Today_Report.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        centerTitle: true,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// Summary Cards
            const Row(
              children: [
                SummaryCard(title: "Today's Orders", value: "12"),
                SizedBox(width: 12),
                SummaryCard(title: "Today's Revenue", value: "₹2,450"),
              ],
            ),

            const SizedBox(height: 20),

            /// Weekly Dynamic Chart
            const DashboardCharts(),

            const SizedBox(height: 30),

            /// Navigation Buttons
            NavButton(
              text: "New Order",
              icon: Icons.add_shopping_cart,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NewOrderScreen(),
                  ),
                );
              },
            ),
            NavButton(
              text: "Food Items",
              icon: Icons.fastfood,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FoodItemScreen(),
                  ),
                );
              },
            ),
            NavButton(
              text: "Reports",
              icon: Icons.bar_chart,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReportScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// ----------------------
/// Dynamic Dashboard Chart
/// ----------------------
enum ChartDataType { orders, revenue }

class DashboardCharts extends StatefulWidget {
  const DashboardCharts({super.key});

  @override
  State<DashboardCharts> createState() => _DashboardChartsState();
}

class _DashboardChartsState extends State<DashboardCharts> {
  ChartDataType _selectedType = ChartDataType.orders;

  final List<double> _orderData = [12, 18, 15, 22, 10, 25, 20];
  final List<double> _revenueData = [2100, 3200, 2500, 4200, 1800, 4500, 3600];

  Widget _bottomTitle(double value, TitleMeta meta) {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    if (value.toInt() < 0 || value.toInt() >= days.length) {
      return const SizedBox.shrink();
    }
    return SideTitleWidget(
      axisSide: meta.axisSide,
      space: 8,
      child: Text(
        days[value.toInt()],
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isOrders = _selectedType == ChartDataType.orders;
    double maxY = isOrders ? 30 : 5000;
    List<double> currentData = isOrders ? _orderData : _revenueData;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Weekly Overview",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    _ToggleBtn(
                      label: "Orders",
                      isSelected: isOrders,
                      onTap: () => setState(() => _selectedType = ChartDataType.orders),
                    ),
                    const SizedBox(width: 8),
                    _ToggleBtn(
                      label: "Revenue",
                      isSelected: !isOrders,
                      onTap: () => setState(() => _selectedType = ChartDataType.revenue),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  alignment: BarChartAlignment.spaceAround,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      tooltipBgColor: Theme.of(context).primaryColor,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          isOrders ? "${rod.toY.toInt()} Orders" : "₹${rod.toY.toInt()}",
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: _bottomTitle,
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  barGroups: List.generate(currentData.length, (index) {
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: currentData[index],
                          width: 16,
                          borderRadius: BorderRadius.circular(4),
                          color: isOrders ? Colors.blue : Colors.green,
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleBtn extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToggleBtn({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.black54,
          ),
        ),
      ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  final String title;
  final String value;

  const SummaryCard({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
          child: Column(
            children: [
              Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ----------------------
/// Updated Navigation Button (Larger Icons)
/// ----------------------
class NavButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final VoidCallback onPressed;

  const NavButton({
    super.key,
    required this.text,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 28), // Increased size from default (24) to 28
        label: Text(
          text,
          style: const TextStyle(fontSize: 18), // Slightly larger text
        ),
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 64), // Increased height from 56 to 64
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}