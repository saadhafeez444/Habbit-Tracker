import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:daily_habbit/models/habbits.dart';

class ProgressScreen extends StatelessWidget {
  final List<Habit> habits;

  const ProgressScreen({super.key, required this.habits});

  @override
  Widget build(BuildContext context) {
    final completed = habits.where((h) => h.isCompleted).length;
    final incomplete = habits.length - completed;

    return Scaffold(
     // appBar: AppBar(
       // title: const Text("Progress Analytics"),
      //),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text("Total Tasks: ${habits.length}", style: const TextStyle(
              fontSize: 18,
              color:  Color.fromARGB(158, 0, 0, 0),
              )),
            const SizedBox(height: 20),

            // Pie Chart
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(
                      value: completed.toDouble(),
                      title: 'Completed\n$completed',
                      color: Colors.green,
                      radius: 80,
                      titleStyle: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    PieChartSectionData(
                      value: incomplete.toDouble(),
                      title: 'Incomplete\n$incomplete',
                      color: Colors.redAccent,
                      radius: 80,
                      titleStyle: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                  sectionsSpace: 4,
                  centerSpaceRadius: 30,
                ),
              ),
            ),

            const SizedBox(height: 30),
            const Text("Task Breakdown", style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color:  Color.fromARGB(158, 0, 0, 0),
              )),

            Expanded(
              child: ListView.builder(
                itemCount: habits.length,
                itemBuilder: (context, index) {
                  final habit = habits[index];
                  return ListTile(
                    title: Text(habit.name, style: TextStyle(color: const Color.fromARGB(158, 0, 0, 0)),),
                    subtitle: Text(habit.description),
                    trailing: Icon(
                      habit.isCompleted ? Icons.check_circle : Icons.cancel,
                      color: habit.isCompleted ? Colors.green : Colors.red,
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
