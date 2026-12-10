import 'package:flutter/material.dart';
import 'library_screen.dart';

/// Reuses the same indexed library search and saved-word filtering.
class SearchScreen extends StatelessWidget{
  const SearchScreen({super.key});
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Search dictionary')),
    body:const SafeArea(child:LibraryScreen()));
}
