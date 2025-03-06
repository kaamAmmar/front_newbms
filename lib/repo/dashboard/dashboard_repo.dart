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
          int totalComplaints = data['complain'] ?? 0;
          return {
            "totalTenants": totalTenants,
            "totalOwners": totalOwners,
            "totalUnits": totalUnits,
            "isLoading": isLoading,
            "complain":totalComplaints
          };  
        } else if (userType == "A") {
          int totalFloor = data['floor'] ?? 0;
          int totalUnits = data['unite'] ?? 0;          
          int totalOwners = data['owner'] ?? 0;
          int totalTenants = data['tenant'] ?? 0;         
          int totalEmployees = data['employee'] ?? 0;
          int totalComplaints = data['complain'] ?? 0;

          return {
            "totalFloor": totalFloor,
            "totalUnits": totalUnits,
            "totalOwners": totalOwners,
            "totalTenants": totalTenants,          
            "isLoading": isLoading,
            "totalEmployees": totalEmployees,
            "complain":totalComplaints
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
        } else {
          int pendingPayments = data['Payments'] ?? 0;
          int openComplaints = data['complain'] ?? 0;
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
        return [];
      }
    } catch (e) {
      print("Error fetching complaints: $e");
      return [];
    }
  }

  Future<List<dynamic>> fetchVisitors(int buildingId) async {
    try {
      final response =
          await _dioHelper.getData(url: "$visitorsListUrl$buildingId");
      if (response.statusCode == 200) {
        final data = response.data;
         return data; 
          } 
         else {
          return []; 
        }
    
     }catch (e) {
      print("Error fetching visitors: $e");
      return [];
    }
  
  }
  Future<List<dynamic>> fetchleave(int buildingId) async {
    try {
      final response =
          await _dioHelper.getData(url: "$leavesListUrl$buildingId");
      if (response.statusCode == 200) {
        final data = response.data["data"];
        // Vérifie que la réponse est une liste

        return data; // Retourne la liste directement
      } else {
        print("Failed to fetch leave : ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("Error fetching leave : $e");
      return [];
    }
  }

 Future<List<dynamic>> fetchFloors(int buildingId) async {
  try {
    final response = await _dioHelper.getData(url: "$floorListUrl$buildingId");


    if (response.statusCode == 200) {
      final data = response.data;
      if (data is List) {
        return data; // Retourne directement la liste si c'est déjà une List
      } else if (data is Map<String, dynamic> && data.containsKey('data')) {
        if (data['data'] is List) {
          return data['data']; // Retourne data['data'] si c'est une Map avec 'data'
        } else {
          return [];
        }
      } else {
        print("Error: Unexpected response format");
        return [];
      }
    } else {
      return [];
    }
  } catch (e) {
    print("Error fetching Floor: $e");
    return [];
  }
}


  Future<List<dynamic>> fetchUnites(int buildingId) async {
    try {
      final response =
          await _dioHelper.getData(url: "$uniteListUrl$buildingId");
    if (response.statusCode == 200) {
      final data = response.data;
      if (data is List) {
        return data; // Retourne directement la liste si c'est déjà une List
      } else if (data is Map<String, dynamic> && data.containsKey('data')) {
        if (data['data'] is List) {
          return data['data']; // Retourne data['data'] si c'est une Map avec 'data'
        } else {
          return [];
        }
      } else {
        print("Error: Unexpected response format");
        return [];
      }
    } else {
      return [];
    }
  }catch (e) {
      print("Error fetching unite: $e");
      return [];
    }
  
  }

 Future<List<dynamic>> fetchOwners(int buildingId) async {
  try {
    print("Fetching owners from: $ownerListUrl$buildingId");
    final response = await _dioHelper.getData(url: "$ownerListUrl$buildingId");
    print("Response status: ${response.statusCode}");
    print("Response data: ${response.data}");
    if (response.statusCode == 200) {
      final data = response.data["data"];
      print("Parsed owners: $data");
      return data;
    } else {
      print("Failed to fetch owners: ${response.statusCode}");
      return [];
    }
  } catch (e) {
    print("Error fetching owners : $e");
    return [];
  }
}
}
