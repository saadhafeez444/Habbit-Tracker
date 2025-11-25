import 'package:flutter/material.dart';
import 'package:daily_habbit/models/habbits.dart';
import 'package:daily_habbit/screens/add_habbit.dart';
import 'package:daily_habbit/widgets/side_drawer.dart';
import 'package:daily_habbit/widgets/date_selector_bar.dart';
import 'package:daily_habbit/widgets/custom_nav_bar.dart';
import 'package:daily_habbit/screens/progressscreen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HabbitTracker extends StatefulWidget {
  const HabbitTracker({super.key});

  @override
  State<HabbitTracker> createState() => _HabbitTrackerState();
}

class _HabbitTrackerState extends State<HabbitTracker> {
  final List<Habit> _habits = [];
  DateTime selectedDate = DateTime.now();
  int _selectedIndex = 0;

  // Search controller and query
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadHabits();
  }
  

  void _loadHabits() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('habits')
        .get();

    final loadedHabits = snapshot.docs.map((doc) {
      return Habit.fromMap(doc.id, doc.data());
    }).toList();

    setState(() {
      _habits.clear();
      _habits.addAll(loadedHabits);
    });
  }

  void _addNewHabit(Habit habit) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('habits')
        .add(habit.toMap());

    setState(() {
      _habits.add(habit..id = docRef.id);
    });
  }

  void _openAddHabitForm() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddHabbit(onSubmit: _addNewHabit),
      ),
    );
  }

  void _onBottomNavTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _onDateSelected(DateTime date) {
    setState(() {
      selectedDate = date;
    });
  }

  void _deleteHabit(String habitId) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  try {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('habits')
        .doc(habitId)
        .delete();

    setState(() {
      _habits.removeWhere((habit) => habit.id == habitId);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Habit deleted successfully')),
    );
  } catch (e) {
    print('❌ Error deleting habit: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Failed to delete habit')),
    );
  }
}


  List<Habit> get _filteredHabits {
    return _habits.where((habit) {
      final matchesDate =
          habit.startDate.year == selectedDate.year &&
          habit.startDate.month == selectedDate.month &&
          habit.startDate.day == selectedDate.day;

      final matchesSearch = habit.name
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());

      return matchesDate && matchesSearch;
    }).toList();
  }

  Widget _buildHabitListPage() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 16),
      DateSelectorBar(
        selectedDate: selectedDate,
        onDateSelected: _onDateSelected,
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: TextField(
          style: TextStyle(
          color: const Color.fromARGB(155, 0, 0, 0),),
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search habit...',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
        ),
      ),
      const SizedBox(height: 10),
      Expanded(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          transitionBuilder: (child, animation) {
            return SizeTransition(
              sizeFactor: animation,
              axisAlignment: 0.0,
              child: child,
            );
          },
          child: _filteredHabits.isEmpty
              ? const Center(
                  key: ValueKey('empty'),
                  child: Text(
                    'No habits found',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              :       ListView.builder(
  key: ValueKey(selectedDate.toIso8601String() + _searchQuery),
  itemCount: _filteredHabits.length,
  itemBuilder: (context, index) {
    final habit = _filteredHabits[index];
    return Dismissible(
      key: Key(habit.id ?? index.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerRight,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: Colors.white,
            title: const Text('Confirm Delete',
            style: TextStyle(
            color:  Color.fromARGB(155, 0, 0, 0),),
            ),
            content: const Text('Are you sure you want to delete this habit?',
            style: TextStyle(
            color:  Color.fromARGB(155, 0, 0, 0),),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) {
        if (habit.id != null) {
          _deleteHabit(habit.id!);
        }
      },
      child: Card(
        color: const Color.fromARGB(255, 245, 247, 250),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: ListTile(
          title: Text(
            habit.name,
            style: TextStyle(
              color: habit.isCompleted ? Colors.grey : Colors.blue,
              decoration: habit.isCompleted
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
            ),
          ),
          subtitle: Text(habit.description),
          trailing: Checkbox(
            value: habit.isCompleted,
            onChanged: (value) {
              setState(() {
                habit.isCompleted = value!;
              });
            },
          ),
        ),
      ),
    );
  },
),

        ),
      ),
    ],
  );
}


  @override
  Widget build(BuildContext context) {
    Widget activePage = _buildHabitListPage();
    String activePageTitle = 'Habit Tracker';

    if (_selectedIndex == 1) {
      activePage = ProgressScreen(habits: _filteredHabits);
      activePageTitle = 'Progress';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(activePageTitle),
        actions: _selectedIndex == 0
            ? [
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _openAddHabitForm,
                ),
              ]
            : null,
      ),
      drawer: const SideDrawer(),
      body: activePage,
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _selectedIndex,
        onTap: _onBottomNavTap,
      ),
    );
  }
}
