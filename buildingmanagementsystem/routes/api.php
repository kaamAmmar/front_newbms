<?php

use App\Http\Controllers\SendEmail;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\BankController;
use App\Http\Controllers\BillController;
use App\Http\Controllers\ChatController;
use App\Http\Controllers\FundController;
use App\Http\Controllers\MenuController;
use App\Http\Controllers\RentController;
use App\Http\Controllers\TypeController;
use App\Http\Controllers\UserController;
use App\Http\Controllers\FloorController;
use App\Http\Controllers\OwnerController;
use App\Http\Controllers\SetupController;
use App\Http\Controllers\UniteController;
use App\Http\Controllers\ImagesController;
use App\Http\Controllers\StatusController;
use App\Http\Controllers\ContratController;
use App\Http\Controllers\PeriodeController;
use App\Http\Controllers\SettingController;
use App\Http\Controllers\VisitorController;
use App\Http\Controllers\BuildingController;
use App\Http\Controllers\ComplainController;
use App\Http\Controllers\CurrencyController;
use App\Http\Controllers\EmployeeController;
use App\Http\Controllers\ValueTypeController;
use App\Http\Controllers\NewPasswordController; 







/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Here is where you can register API routes for your application. These
| routes are loaded by the RouteServiceProvider within a group which
| is assigned the "api" middleware group. Enjoy building your API!
|
*/

/**routes pour Users **/

Route::get('searchUser/{key}', [UserController::class, 'searchUser']);
Route::get('searchEmployee/{key}', [UserController::class, 'searchEmployee']);
Route::get('searchMenu/{key}', [MenuController::class, 'searchMenu']);
Route::get('getType/{key}', [UserController::class, 'getType']);
Route::get('getContrat', [ContratController::class, 'getContrat']);
Route::get('getConById/{id}', [ContratController::class, 'getConById']);
Route::get('countUsers/{id}', [UserController::class, 'countUsers']);
Route::get('countUsersById/{id}', [UserController::class, 'countUsersById']);
Route::get('countAdmin', [UserController::class, 'countAdmin']);
Route::get('countAdminById/{id}', [UserController::class, 'countAdminById']);
Route::get('countTenantById/{id}', [UserController::class, 'countTenantById']);
Route::get('countEmpById/{id}', [UserController::class, 'countEmpById']);
Route::get('countOwnerById/{id}', [UserController::class, 'countOwnerById']);
Route::get('countUnitById/{id}', [UniteController::class, 'countUnitById']);


Route::get('getSum/{id}', [BillController::class, 'getSum']);
Route::get('percentageUsers', [UserController::class, 'percentageUsers']);
Route::post('forgot-password', [NewPasswordController::class, 'forgotPassword']);
Route::post('reset-password', [NewPasswordController::class, 'reset']);
Route::post('email/verification-notification', [EmailVerificationController::class, 'sendVerificationEmail'])->middleware('auth:sanctum');
Route::get('verify-email/{id}/{hash}', [EmailVerificationController::class, 'verify'])->name('verification.verify')->middleware('auth:sanctum');
Route::get('listUnitTypes', [TypeController::class, 'listUnitTypes']);
Route::get('list/{building_id}', [UniteController::class, 'list']);
Route::get('listAll', [UniteController::class, 'listAll']);
Route::get('listOwners', [UserController::class, 'listOwners']);
Route::get('listOwnersByBuilding/{id}', [UserController::class, 'listOwnersByBuilding']);
Route::get('getUserToLogin', [UserController::class, 'getUserToLogin']);
Route::get('listMenus', [MenuController::class, 'listMenus']);

Route::get('listPeriodTypes', [TypeController::class, 'listPeriodTypes']);
Route::get('listBills', [TypeController::class, 'listBills']);
Route::get('getBills', [BillController::class, 'getBills']);
Route::get('getBill/{bill_id}', [BillController::class, 'getBill']);
Route::get('listBillsBuilding/{id}', [BillController::class, 'listBillsBuilding']);
Route::get('buildingdata/{id}', [BuildingController::class, 'buildingdata']);

Route::put('updateBill/{bill_id}', [BillController::class, 'updateBill']);
Route::delete('deleteBill/{id}', [BillController::class, 'deleteBill']);


/* Currency routes*/
Route::get('listCurrency', [CurrencyController::class, 'listCurrency']);
Route::get('getCurrency/{id}', [CurrencyController::class, 'getCurrency']);
Route::delete('DeleteCurrency/{id}', [CurrencyController::class, 'destroy']);




Route::put('updateUser/{user_id}', [UserController::class, 'updateUser']);




Route::put('updateFloor/{floor_id}', [FloorController::class, 'updateFloor']);
Route::delete('deleteFloor/{floor_id}', [FloorController::class, 'deleteFloor']);

Route::post('updatePicture/{user_id}', [UserController::class, 'updatePicture']);
Route::delete('deleteUser/{user_id}', [UserController::class, 'delete']);
Route::get('getEmployees', [UserController::class, 'getEmployees']);
Route::get('getOwner/{building_id}', [UserController::class, 'getOwner']);
Route::get('getTenant/{building_id}', [UserController::class, 'getTenant']);

Route::get('countTenants', [UserController::class, 'countTenants']);

Route::get('listTenants', [UserController::class, 'listTenants']);
Route::get('getTenants', [UserController::class, 'getTenants']);
Route::get('getTenantsReports',[UserController::class, 'getTenantsbyStatus']);



/** Routes visitors**/
Route::get('listVisitors', [VisitorController::class, 'listVisitors']);
Route::get('getDiff', [VisitorController::class, 'getDiff']);
Route::post('addVisitor', [VisitorController::class, 'addVisitor']);
Route::get('searchVisitor/{key}', [VisitorController::class, 'searchVisitor']);
Route::delete('deleteVisitor/{id}', [VisitorController::class, 'deleteVisitor']);
Route::get('getVisitorsReports',[VisitorController::class, 'getVisitors']);



Route::post('addComplain', [ComplainController::class, 'addComplain']);
Route::post('addContract', [ContratController::class, 'addContract']);
Route::post('addCurrency', [CurrencyController::class, 'addCurrency']);
Route::post('addCurrencySetup', [SetupController::class, 'addCurrencySetup']);
Route::put('updateCurrency/{id}', [CurrencyController::class, 'updateCurrency']);
Route::put('updateCurrencySetup/{user_id}', [SetupController::class, 'updateCurrencySetup']);
Route::get('searchCurrency/{key}', [CurrencyController::class, 'searchCurrency']);
Route::get('listComplain', [ComplainController::class, 'listComplain']);
Route::get('listSetup', [SetupController::class, 'listSetup']);

Route::group(['prefix' => 'auth'],
  function () {
  Route::post('login', [UserController::class, 'login']);
  Route::get('getUser/{user_id}', [UserController::class, 'getUser']);
  Route::post('addUser', [UserController::class, 'addUser']);
  Route::post('updateUser/{user_id}', [UserController::class, 'updateUser']);
  
  Route::post('addMessage', [ChatController::class, 'addMessage']);
  Route::get('listChats/{userId}', [ChatController::class, 'listChats']);
  Route::get('listUser', [UserController::class, 'listUser']);
  Route::get('getChats/{id}', [ChatController::class, 'getChats']);
  Route::group(['middleware' => 'auth:sanctum'], function () {
    Route::get('logout', [AuthController::class, 'logout']);
    Route::get('user', [AuthController::class, 'user']);
  });
});


Route::put('updateOwner/{id}', [OwnerController::class, 'updateOwner']);
Route::get('search/{key}', [OwnerController::class, 'search']);
Route::get('listOwner', [OwnerController::class, 'listOwner']);
Route::get('listOwnerByBuilding/{id}', [OwnerController::class, 'listOwnerByBuilding']);
Route::get('getOwner/{id}', [OwnerController::class, 'getOwner']);
Route::delete('delete/{id}', [OwnerController::class, 'delete']);

/**routes pour Units **/
Route::post('addUnite', [UniteController::class, 'addUnite']);
Route::post('addBill', [BillController::class, 'addBill']);
Route::post('addFund', [FundController::class, 'addFund']);
Route::get('test/{building_id}/{floor_id}', [UniteController::class, 'test']);

Route::delete('deleteUnit/{id}', [UniteController::class, 'deleteUnit']);
Route::put('updateUnit/{id}', [UniteController::class, 'updateUnit']);
Route::put('updateFl/{id}', [UniteController::class, 'updateFl']);
Route::get('searchUnit/{key}', [UniteController::class, 'searchUnit']);
Route::get('getUnit/{unit_id}', [UniteController::class, 'getUnit']);
Route::get('getRent/{unit_id}', [UniteController::class, 'getRent']);


Route::get('getUniteByStatus',[UniteController::class, 'getUnitsByStatus']);




Route::get('getComplain/{compl_id}', [ComplainController::class, 'getComplain']);
Route::get('getComplUser/{user_id}', [ComplainController::class, 'getComplUser']);

Route::get('getFloor/{floor_id}', [FloorController::class, 'getFloor']);

Route::get('countComplain', [ComplainController::class, 'countComplain']);
Route::get('getComplainByDate', [ComplainController::class, 'getComplainByDate']);
Route::get('getAllByDate', [ComplainController::class, 'getAllByDate']);
Route::get('getContratById', [ContratController::class, 'getContratById']);
Route::put('updateComplain/{compl_id}', [ComplainController::class, 'updateComplain']);
Route::get('getComplainByBuilding/{building_id}', [ComplainController::class, 'getComplainByBuilding']);
Route::put('updateStatus/{compl_id}', [ComplainController::class, 'updateStatus']);

Route::get('getComplainById/{compl_id}', [ComplainController::class, 'getComplainById']);
Route::get('getComp/{compl_id}', [ComplainController::class, 'getComp']);
Route::delete('deleteComplain/{compl_id}', [ComplainController::class, 'deleteComplain']);
Route::get('searchComplain/{key}', [ComplainController::class, 'searchComplain']);
Route::post('addStatus', [StatusController::class, 'addStatus']);
Route::get('listStatus', [StatusController::class, 'listStatus']);
Route::get('countStatus', [StatusController::class, 'countStatus']);
Route::get('getStatus/{status_id}', [StatusController::class, 'getStatus']);
Route::get('getSetup/{user_id}', [SetupController::class, 'getSetup']);

Route::get('listUnite', [UniteController::class, 'listUnite']);
Route::get('countUnit', [UniteController::class, 'countUnit']);
Route::get('countBuildings', [BuildingController::class, 'countBuildings']);
Route::get('searchBuilding/{key}', [BuildingController::class, 'searchBuilding']);



/**routes pour Floors**/
Route::post('addFloor', [FloorController::class, 'addFloor']);
Route::get('listFloor', [FloorController::class, 'listFloor']);
Route::get('floorByBuilding', [FloorController::class, 'floorByBuilding']);
Route::get('searchFloor/{key}', [FloorController::class, 'searchFloor']);
Route::get('listFloorBuilding/{id}', [FloorController::class, 'listFloorBuilding']);
Route::get('countFloors/{id}', [FloorController::class, 'countFloors']);
Route::get('countFloorById/{id}', [FloorController::class, 'countFloorById']);


/** routes pour Employees  **/
Route::post('addEmployee', [EmployeeController::class, 'addEmployee']);
Route::get('listEmployee', [EmployeeController::class, 'listEmployee']);
Route::get('countEmployees', [EmployeeController::class, 'countEmployees']);
Route::delete('deleteEmployee/{id}', [EmployeeController::class, 'deleteEmployee']);
Route::get('searchEmployee/{key}', [EmployeeController::class, 'searchEmployee']);

/** Routes Pour Menu **/
Route::get('all', [MenuController::class, 'all']);

/** Routes Pour Building **/
Route::get('listBuildings', [BuildingController::class, 'listBuildings']);
Route::post('addBuilding', [BuildingController::class, 'addBuilding']);
Route::get('getBuilding/{building_id}', [BuildingController::class, 'getBuilding']);
Route::post('store', [ImagesController::class, 'store']);
Route::delete('delete/{id}', [BuildingController::class, 'delete']);


/** Routes Pour Banks **/
Route::get('listBankName', [BankController::class, 'listBankName']);
Route::get('getBank/{id}', [BankController::class, 'getBank']);
Route::post('addBank', [BankController::class, 'addBank']);
Route::put('updateBank/{id}', [BankController::class, 'updateBank']);
Route::get('searchBank/{key}', [BankController::class, 'searchBank']);

/** Routes Pour Contrat **/
Route::get('/printcontrat/{id}', [ContratController::class, 'samplePDF']);
Route::get('/download-pdf/{id}', [ContratController::class, 'downloadPDF']);


/** Routes Pour les values Types **/
Route::get('/listTypes/{code}',[ValueTypeController::class,'getTypes']); 


/** Routes for sending emails  **/

Route::post('send-emails',[SendEmail::class,'sendEmail']);
Route::get('list-users',[UserController::class,'getUserToSendEmail']);
Route::post('send-sms',[SendSMS::class,'sendSMS']);



/** Routes for period*/

Route::post('addPeriod',[PeriodeController::class,'addPeriod']);
Route::get('getPeriode',[PeriodeController::class,'getPeriodes']);
Route::get('getAlll',[PeriodeController::class,'getAllPeriodes']);
Route::delete('deleteYear',[PeriodeController::class,'deleteYear']);
/** Routes for contrats*/

Route::get('getContratReport',[ContratController::class,'getContratReport']);
Route::get('ReceiptsContrats',[ContratController::class,'getContratsReceipts']);
Route::get('getContrat/{id}',[ContratController::class,'getConById']);

/** Fund reports */
Route::get('getFundReports',[FundController::class, 'getFunds']);



/** Routes for rents */
Route::post('addRent',[RentController::class,'create']); 
Route::get('getAllRents',[RentController::class,'index']); 
Route::delete('deleteRent/{id}',[RentController::class,'destroy']);
Route::get('getRentById/{id}',[RentController::class,'getRentById']); 
Route::put('updateRent/{rent_id}',[RentController::class,'update']);


/* Routes for settings */

Route::get('currencySettings',[SettingController::class,'getCurrenySettings']); 
Route::put('updateCurrencySettings',[SettingController::class,'update']); 