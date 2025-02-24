<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\ContratController;

/*
|--------------------------------------------------------------------------
| Web Routes
|--------------------------------------------------------------------------
|
| Here is where you can register web routes for your application. These
| routes are loaded by the RouteServiceProvider within a group which
| contains the "web" middleware group. Now create something great!
|
*/

Route::get('/', function () {
    return view('welcome');
});
Route::get('upload', function(){

});
Route::get('/download-pdf/{id}', [ContratController::class, 'downloadPDF']);
Route::get('/printcontrat/{id}', [ContratController::class, 'samplePDF']);

