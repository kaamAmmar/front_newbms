import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:newbms/util/cache_helper.dart';

import '../../controllers/bloc/global_bloc.dart';
import '../Admin/home_admin_screen.dart';
import '../Owner/home_owner_screen.dart';
import '../Tenant/home_tenant_screen.dart';
import '../employe_screen/home_employee_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    String userType =CacheHelper.getData(key: "user_type");
    return BlocConsumer<GlobalBloc, GlobalState>(
      listener: (context, state) {
      },
      builder: (context, state) {
        return Scaffold(
            appBar: AppBar(
          title: Text("Welcome, ${state.userName}"),
          backgroundColor: Colors.teal,
          primary: true,
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.person),
              onPressed: () {
                
              },
            )
          ],
        ),
        body:userType=="A"?const HomeAdminScreen():userType=="E"?const HomeEmployeeScreen():userType=="O"?const HomeOwnerScreen():const HomeTenantScreen()
        
        );
      },
    );
  }
}
