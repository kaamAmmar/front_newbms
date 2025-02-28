import 'package:newbms/shared/constants.dart';
import 'package:newbms/util/cache_helper.dart';
import 'package:newbms/util/dio_helper.dart';

class DashboardRepo {
  final DioHelper _dioHelper = DioHelper();
  Future<Map<String, dynamic>> fetchDashboardData(int buildingId) async {
    try {
      final response =
          await _dioHelper.getData(url: "$dashboardDataUrl$buildingId");
      if (response.statusCode == 200) {
        var data = response.data;
        String userType = CacheHelper.getData(
          key: "user_type",
        );
                  bool isLoading = false;

        if (userType == "E") {
          int totalTenants = data['tenant'] ?? 0;
          int totalOwners = data['owner'] ?? 0;
          int totalUnits = data['unite'] ?? 0;
          return {
            "totalTenants": totalTenants,
            "totalOwners": totalOwners,
            "totalUnits": totalUnits,
            "isLoading": isLoading
          };
        } else if (userType == "A") {
          int totalTenants = data['tenant'] ?? 0;
          int totalOwners = data['owner'] ?? 0;
          int totalUnits = data['unite'] ?? 0;
          int totalFloor = data['floor'] ?? 0;
          int totalEmployees = data['employee'] ?? 0;

          return {
            "totalTenants": totalTenants,
            "totalOwners": totalOwners,
            "totalUnits": totalUnits,
            "totalFloor": totalFloor,
            "isLoading": isLoading,
            "totalEmployees": totalEmployees,
          };
        } else if (userType == "O") {
          int totalUnits = data['unite'] ?? 0;
          int totalRenters = data['complain'] ?? 0;
          int totalEmployees = data['employee'] ?? 0;
          int totalFunds = data['floor'] ?? 0;
          return {
            "totalUnits": totalUnits,
            "totalRenters": totalRenters,
            "totalEmployees": totalEmployees,
            "totalFunds": totalFunds,
            "isLoading": isLoading
          };
        }else{
          int pendingPayments = data['Payments'] ?? 0;
          int openComplaints = data['Complaints'] ?? 0;
          int maintenanceRequests = data['Maintenance'] ?? 0;
          int totalNotices = data['Notices'] ?? 0;
          return {
            "pendingPayments": pendingPayments,
            "openComplaints": openComplaints,
            "maintenanceRequests": maintenanceRequests,
            "totalNotices": totalNotices,
            "isLoading": isLoading
          };
        }
      } else {
        print("Erreur: Impossible de récupérer les données du tableau de bord");
        return {
          "totalTenants": 0,
          "totalOwners": 0,
          "totalUnits": 0,
          "isLoading": false
        };
      }
    } catch (e) {
      print("Erreur lors du chargement des données: $e");
      return {
        "totalTenants": 0,
        "totalOwners": 0,
        "totalUnits": 0,
        "isLoading": false
      };
    }
  }
   Future<List<dynamic>> fetchComplaints(int buildingId) async {
    try {
      
       final response =
          await _dioHelper.getData(url: "$complainsListUrl$buildingId");
      

      if (response.statusCode == 200) {
        final data = response.data;
       
          return data['data']; // Adaptez selon la structure réelle de l'API
         
      
      } else {
        
        return[];
      }
    } catch (e) {
      print("Error fetching complaints: $e");
      return [];
     
    }
  }

}
