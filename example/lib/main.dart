import 'package:flutter/material.dart';
import 'package:loaders/drink_loader.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Drink Loader Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const DemoScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class DemoScreen extends StatelessWidget {
  const DemoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Drink Loader Animation')),
      body: const Center(
        child: DrinkLoader(
          width: 150,
          height: 280,
          outlineColor: Colors.black,
          liquidColor: Colors.black,
          animationDuration: Duration(milliseconds: 3500),
          logoWidget: null,
        ),
      ),
    );
  }
}
