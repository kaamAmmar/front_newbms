part of 'global_bloc.dart';

@immutable
 class GlobalState extends Equatable{
  final String userId;
  final String userName;
  final String userEmail;
  final String userImage;
  final bool isLoggedIn;
  final int totalTenants;
  final int totalOwners;
  final int totalUnits;
  final int buildingId;
  final bool isLoading;
  final int totalFloor;
  final int totalRenters;
  final int totalEmployees;
  final int totalFunds;
  final int pendingPayments ;
  final int openComplaints;
  final int maintenanceRequests;
  final int totalNotices ;
  final List<dynamic> complaints;
  final List<dynamic> visitors ;
  final List<dynamic> leaveRequests;
  final List<dynamic> floors;
  final List<dynamic> units;
  final List<dynamic> owners;

   const GlobalState({
     this.userName ="",
     this.userEmail ="",
     this.isLoggedIn =false,
      this.userId ="",
      this.userImage ="",
      this.totalTenants =0,
      this.totalOwners =0,
      this.totalUnits =0,
      this.buildingId =0,
      this.isLoading =true,
      this.totalFloor=0,
      this.totalRenters=0,
      this.totalEmployees=0,
      this.totalFunds=0,
      this.pendingPayments=0,
      this.openComplaints=0,
      this.maintenanceRequests=0,
      this.totalNotices=0,
      this.complaints = const [],
      this.visitors = const [],
      this.leaveRequests = const[],
      this.floors = const[],
      this.units = const[],
      this.owners = const[],
   });
  
  
  

  GlobalState copyWith({
    String? userName,
    String? userEmail,
    bool? isLoggedIn  ,
    String? userId,
    String? userImage,
    int? totalTenants,
    int? totalOwners,
    int? totalUnits,
    bool? isLoading ,
    int? totalFloor,
    int? totalRenters,
    int? totalEmployees,
    int? totalFunds,
    int? pendingPayments,
    int? openComplaints,
    int? maintenanceRequests,
    int? totalNotices,
    List<dynamic>? complaints,
    List<dynamic>? visitor,
    List<dynamic>? leaveRequests,
    List<dynamic>? floors,
    List<dynamic>? units,
    List<dynamic>? owners,

  }) {
    return GlobalState(
          userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      userId: userId ?? this.userId,
      userImage: userImage ?? this.userImage,
      totalTenants: totalTenants ?? this.totalTenants,
      totalOwners: totalOwners ?? this.totalOwners,
      totalUnits: totalUnits ?? this.totalUnits,
      isLoading: isLoading ?? this.isLoading,
      totalFloor: totalFloor ?? this.totalFloor,
      totalRenters: totalRenters?? this.totalRenters,
      totalEmployees: totalEmployees?? this.totalEmployees,
      totalFunds: totalFunds ?? this.totalFunds,
      pendingPayments: pendingPayments ?? this.pendingPayments,
      openComplaints: openComplaints ?? this.openComplaints,
      maintenanceRequests: maintenanceRequests ?? this.maintenanceRequests,
      totalNotices: totalNotices ?? this.totalNotices,
      complaints: complaints ?? this.complaints,
      visitors: visitor ?? this.visitors,
      leaveRequests: leaveRequests??this.leaveRequests,
      floors: floors??this.floors,
      units: units??this.units,
      owners: owners??this.owners,
      
 
    );
  }
  
  @override
  List<Object?> get props => [userName, userEmail, isLoggedIn, userId, userImage, totalTenants, totalOwners, totalUnits, isLoading, totalFloor,
  totalRenters, totalEmployees, totalFunds, pendingPayments, openComplaints, maintenanceRequests, totalNotices, complaints,visitors,leaveRequests,floors,units,owners];
 }


