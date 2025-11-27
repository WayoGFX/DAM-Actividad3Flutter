import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void
main() {
  runApp(
    const FrutasApp(),
  );
}

class FrutasApp
    extends
        StatelessWidget {
  const FrutasApp({
    Key? key,
  }) : super(
         key: key,
       );

  @override
  Widget build(
    BuildContext context,
  ) {
    return MaterialApp(
      title: 'Inventario de Frutas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ), // pantalla principal
      home: const HomeScreen(),
    );
  }
}
