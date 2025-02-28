import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:newbms/screens/login/auth_screen.dart';
import 'package:newbms/util/cache_helper.dart';
import 'package:newbms/util/dio_helper.dart';

import 'controllers/bloc/global_bloc.dart';

void main() async {
  runApp(const MyApp());
  DioHelper.init();
  await CacheHelper.init();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GlobalBloc(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'BMS App',
        theme: ThemeData(
          primarySwatch: Colors.teal,
          scaffoldBackgroundColor: Colors.teal[50],
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal, // Couleur du bouton
              foregroundColor: Colors.white, // Couleur du texte
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          checkboxTheme: CheckboxThemeData(
            checkColor: MaterialStateProperty.all(Colors.white),
            fillColor: MaterialStateProperty.all(Colors.teal),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor:
                  Colors.teal, // Couleur du texte des boutons textuels
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            labelStyle: TextStyle(color: Colors.teal[900]),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.teal),
              borderRadius: BorderRadius.circular(10),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.teal.shade300),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        home: AuthScreen(),
      ),
    );
  }
}
