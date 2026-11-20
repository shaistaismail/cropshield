
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';



import '../../../core/routes/app_routes.dart';

import '../../../core/widgets/loader.dart';

import '../../core/constant/app_color.dart';

import '../../core/widgets/form_card.dart';

import '../providers/auth_provider.dart';

import '../providers/form_provider.dart';





class MyFarmsScreen extends StatefulWidget {

const MyFarmsScreen({super.key});



@override

State<MyFarmsScreen> createState() => _MyFarmsScreenState();

}



class _MyFarmsScreenState extends State<MyFarmsScreen> {

@override

void initState() {

super.initState();

WidgetsBinding.instance.addPostFrameCallback((_) {

final uid = context.read<AuthProvider>().uid;

if (uid.isNotEmpty) context.read<FarmProvider>().init(uid);

});

}



Future<void> _confirmDelete(String id, String name) async {

final yes = await showDialog<bool>(

context: context,

builder: (_) => AlertDialog(

title: const Text('Farm delete karein?'),

content: Text('"$name" hamesha ke liye hat jayega.'),

actions: [

TextButton(

onPressed: () => Navigator.pop(context, false),

child: const Text('Cancel')),

TextButton(

onPressed: () => Navigator.pop(context, true),

child: const Text('Delete',

style: TextStyle(color: AppColors.danger))),

],

),

);

if (yes == true && mounted) {

context.read<FarmProvider>().deleteFarm(id);

}

}



@override

Widget build(BuildContext context) {

final p = context.watch<FarmProvider>();



return Scaffold(

appBar: AppBar(
backgroundColor: Colors.green.shade300,

title: const Text('My Farms'),

actions: [

IconButton(

icon: const CircleAvatar(

backgroundColor: AppColors.primary,

child: Icon(Icons.add, color: Colors.white),

),

onPressed: () => Navigator.pushNamed(context, AppRoutes.addFarm),

),

const SizedBox(width: 8),

],

),

body: p.isLoading

? const Loader()

    : p.farms.isEmpty

? const Center(

child: Text('Abhi koi farm nahi.\nUpar + dabakar add karein.',

textAlign: TextAlign.center))

    : ListView.separated(

padding: const EdgeInsets.all(16),

itemCount: p.farms.length,

separatorBuilder: (_, _) => const SizedBox(height: 12),

itemBuilder: (_, i) {

final f = p.farms[i];

return FarmCard(

farm: f,

onStatusTap: () => p.toggleStatus(f),

onLongPress: () => _confirmDelete(f.id, f.name),

);

},

),

);

}

}