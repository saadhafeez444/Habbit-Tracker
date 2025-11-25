import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
//import 'package:daily_habbit/screens/login.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  final _formKey = GlobalKey<FormState>();

  String firstName = '';
  String lastName = '';
  String email = '';
  String password = '';
  bool agreeToTerms = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Registration Form'),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/cloud.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 100,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'Welcome',
                style: GoogleFonts.lato(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 70,
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 40),
              child: Card(
                elevation: 28,
                shadowColor: const Color.fromARGB(255, 30, 165, 228),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Text(
                          'Registration Form',
                          style: GoogleFonts.lato(
                            color: const Color.fromARGB(255, 30, 165, 228),
                            fontWeight: FontWeight.bold,
                            fontSize: 30,
                          ),
                        ),
                        TextFormField(
                          style: TextStyle(
                           color: const Color.fromARGB(155, 0, 0, 0),),
                          decoration: InputDecoration(
                            labelText: 'First Name',
                            labelStyle: TextStyle(
                              color: const Color.fromARGB(255, 30, 165, 228),
                            ),
                          ),
                          validator: (value) =>
                              value == null || value.isEmpty ? 'Enter first name' : null,
                          onSaved: (value) => firstName = value ?? '',
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          style: TextStyle(
                           color: const Color.fromARGB(155, 0, 0, 0),),
                          decoration: InputDecoration(
                            labelText: 'Last Name',
                            labelStyle: TextStyle(
                              color: const Color.fromARGB(255, 30, 165, 228),
                            ),
                          ),
                          validator: (value) =>
                              value == null || value.isEmpty ? 'Enter last name' : null,
                          onSaved: (value) => lastName = value ?? '',
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          style: TextStyle(
                           color: const Color.fromARGB(155, 0, 0, 0),),
                          decoration: InputDecoration(
                            labelText: 'Email',
                            labelStyle: TextStyle(
                              color: const Color.fromARGB(255, 30, 165, 228),
                            ),
                          ),
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Enter email';
                            if (!value.contains('@')) return 'Enter valid email';
                            return null;
                          },
                          onSaved: (value) => email = value ?? '',
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          style: TextStyle(
                           color: const Color.fromARGB(155, 0, 0, 0),),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            labelStyle: TextStyle(
                              color: const Color.fromARGB(255, 30, 165, 228),
                            ),
                          ),
                          obscureText: true,
                          validator: (value) => value == null || value.length < 6
                              ? 'Password must be at least 6 characters'
                              : null,
                          onSaved: (value) => password = value ?? '',
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Checkbox(
                              value: agreeToTerms,
                              onChanged: (value) {
                                setState(() {
                                  agreeToTerms = value ?? false;
                                });
                              },
                            ),
                            Flexible(
                              child: Text(
                                'I agree to all the terms and conditions',
                                style: TextStyle(
                                  color: const Color.fromARGB(255, 30, 165, 228),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20),
                        OutlinedButton(
  onPressed: () async {
    if (_formKey.currentState!.validate()) {
      if (!agreeToTerms) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You must agree to terms')),
        );
        return;
      }

      _formKey.currentState!.save();

      try {
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);

        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .set({
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'agreedToTerms': agreeToTerms,
          'createdAt': FieldValue.serverTimestamp(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User registered successfully')),
        );

        if (!mounted) return;
        print("Navigating back to Login screen");
        Navigator.of(context).pop();  // Just pop back to login screen
      } on FirebaseAuthException catch (e) {
        String message = 'Registration error';
        if (e.code == 'email-already-in-use') {
          message = 'The email address is already in use by another account.';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  },
  child: const Text('Submit'),
),

                      ],
                    ),
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
