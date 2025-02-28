import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:newbms/repo/dashboard/dashboard_repo.dart';
import 'package:newbms/util/cache_helper.dart';

part 'global_event.dart';
part 'global_state.dart';

class GlobalBloc extends Bloc<GlobalEvent, GlobalState> {
  GlobalBloc() : super(const GlobalState()) {
   
    on<GlobalLoadUserDataEvent>(_onLoadUserData);
    on<GlobalfetchComplainWithBuildingIdEvent>(_onFetchComplainWithBuildingId);
  }

  FutureOr<void> _onLoadUserData(GlobalLoadUserDataEvent event, Emitter<GlobalState> emit) async{
     String userName = CacheHelper.getData(key: "user_name") ?? "Employé";
    String  userId = CacheHelper.getData(key:"user_id") ?? "";
    String  userImage = CacheHelper.getData(key:"user_image") ?? "";
      int buildingId = int.tryParse(CacheHelper.getData(key:"building_id") ?? "") ?? 0;
      final DashboardRepo dashboardRepo = DashboardRepo();
      Map<String,dynamic> response =await dashboardRepo.fetchDashboardData(buildingId);
      String userType = CacheHelper.getData(
          key: "user_type",
        );
        int totalTenants=0;
        int totalOwners=0;
        int totalUnits=0;
        int totalFloor=0;
        int totalRenters=0;
        int totalEmployees=0;
        int totalFunds=0;
        int pendingPayments=0;
        int openComplaints=0;
        int maintenanceRequests=0;
        int totalNotices=0;


        if(userType=="E"){
 totalTenants = response['totalTenants'] ?? 0;
       totalOwners = response['totalOwners'] ?? 0;
       totalUnits = response['totalUnits'] ?? 0;
        }else if(userType=="A"){
          totalTenants = response['totalTenants'] ?? 0;
        totalOwners = response['totalOwners'] ?? 0;
        totalUnits = response['totalUnits'] ?? 0;
         totalFloor = response['totalFloor'] ?? 0;
         totalEmployees = response['totalEmployees'] ?? 0;

        }else if(userType=="O"){
          totalUnits = response['totalUnits'] ?? 0;
        totalRenters = response['totalRenters'] ?? 0;
        totalEmployees = response['totalEmployees'] ?? 0;
        totalFunds = response['totalFunds'] ?? 0;
        }else{
          //tenantType
           pendingPayments = response['Payments'] ?? 0;
           openComplaints = response['Complaints'] ?? 0;
           maintenanceRequests = response['Maintenance'] ?? 0;
           totalNotices = response['Notices'] ?? 0;
        }
      
      bool isLoading = response['isLoading'] ?? false;
      emit(state.copyWith(
        totalFloor: totalFloor,
        userName: userName,
        userId: userId,
        userImage: userImage,
        totalTenants: totalTenants,
        totalOwners: totalOwners,
        totalUnits: totalUnits,
        isLoading: isLoading,
        totalRenters: totalRenters,
        totalEmployees: totalEmployees,
        totalFunds: totalFunds,
        pendingPayments: pendingPayments,
        openComplaints: openComplaints,
        maintenanceRequests: maintenanceRequests,
        totalNotices: totalNotices,
      ));




  }



  FutureOr<void> _onFetchComplainWithBuildingId(GlobalfetchComplainWithBuildingIdEvent event, Emitter<GlobalState> emit)async {
    final DashboardRepo dashboardRepo = DashboardRepo();
    final String buildingId = CacheHelper.getData(key: "building_id");
    final List<dynamic> complaints = await dashboardRepo.fetchComplaints(int.tryParse(buildingId)??0);
    emit(state.copyWith(complaints: complaints));

  }
}
