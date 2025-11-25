import 'package:flutter/material.dart';
import 'package:daily_habbit/models/habbits.dart';

class AddHabbit extends StatefulWidget {
  final Function(Habit) onSubmit;

  const AddHabbit({super.key, required this.onSubmit});

  @override
  State<AddHabbit> createState() => _NewHabitFormState();
}

class _NewHabitFormState extends State<AddHabbit> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _description = '';
  DateTime _startDate = DateTime.now();

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      widget.onSubmit(
        Habit(
          name: _name,
          description: _description,
          startDate: _startDate,
          isCompleted: false,
        ),
      );
      Navigator.pop(context);
    }
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add New Habit")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Card(
            color: const Color.fromARGB(255, 30, 165, 228),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Habit Name',
                        labelStyle: TextStyle(color: Colors.white),
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Please enter a name' : null,
                      onSaved: (value) => _name = value!,
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        labelStyle: TextStyle(color: Colors.white),
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Please enter a description' : null,
                      onSaved: (value) => _description = value!,
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "Start Date: ${_startDate.toLocal().toString().split(' ')[0]}",
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.calendar_today, color: Colors.white),
                          onPressed: _pickDate,
                        ),
                      ],
                    ),
                    const SizedBox(height: 29),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            _formKey.currentState!.reset();
                            setState(() {
                              _name = '';
                              _description = '';
                              _startDate = DateTime.now();
                            });
                          },
                          icon: const Icon(Icons.restart_alt),
                          label: const Text('Reset', style: TextStyle(color: Colors.white)),
                        ),
                        const SizedBox(width: 7),
                        OutlinedButton.icon(
                          onPressed: _submitForm,
                          icon: const Icon(Icons.add),
                          label: const Text('Add Habit', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
