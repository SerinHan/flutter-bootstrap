import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class ExpenseChart extends StatefulWidget {
  final Map<String, double> categoryTotals;
  const ExpenseChart({super.key, required this.categoryTotals});

  @override
  State<ExpenseChart> createState() => _ExpenseChartState();
}

class _ExpenseChartState extends State<ExpenseChart> {
  int touchedIndex = -1;
  String? selectedCategoryInfo;
  Set<String> hiddenCategories = {};

  @override
  Widget build(BuildContext context) {
    var visibleEntries = widget.categoryTotals.entries
        .where((entry) => !hiddenCategories.contains(entry.key))
        .toList();

    List<PieChartSectionData> sections = visibleEntries.asMap().entries.map((mapEntry) {
      int index = mapEntry.key;
      var entry = mapEntry.value;
      final isTouched = index == touchedIndex;

      return PieChartSectionData(
        value: entry.value,
        showTitle: false,
        radius: isTouched ? 60 : 40,
        color: Colors.primaries[entry.key.hashCode % Colors.primaries.length],
      );
    }).toList();

    return Column(
      children: [
        SizedBox(
          height: 250,
          child: PieChart(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: sections,
              pieTouchData: PieTouchData(
                touchCallback: (FlTouchEvent event, pieTouchResponse) {
                  if (event is FlTapUpEvent && pieTouchResponse != null && pieTouchResponse.touchedSection != null) {
                    setState(() {
                      touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                      var entry = visibleEntries[touchedIndex];
                      selectedCategoryInfo = "${entry.key}: \$${entry.value.toStringAsFixed(2)}";
                    });
                  } else if (event is FlTapUpEvent) {
                    setState(() {
                      touchedIndex = -1;
                      selectedCategoryInfo = null;
                    });
                  }
                },
              ),
            ),
          ),
        ),
        if (selectedCategoryInfo != null)
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(selectedCategoryInfo!, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          children: widget.categoryTotals.keys.map((category) {
            bool isHidden = hiddenCategories.contains(category);
            return InkWell(
              onTap: () => setState(() {
                isHidden ? hiddenCategories.remove(category) : hiddenCategories.add(category);
              }),
              child: Opacity(
                opacity: isHidden ? 0.3 : 1.0,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 12, height: 12, color: Colors.primaries[category.hashCode % Colors.primaries.length]),
                    const SizedBox(width: 4),
                    Text(category, style: TextStyle(decoration: isHidden ? TextDecoration.lineThrough : null)),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}