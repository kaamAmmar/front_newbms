<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateEmployeeSalarySetupTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        Schema::create('employee_salary_setups', function (Blueprint $table) {
            $table->unsignedInteger('user_id');
            $table->foreign('user_id')->references('user_id')->on('users')->onDelete('CASCADE')->onUpdate('CASCADE');
            $table->unsignedInteger('building_id');
            $table->foreign('building_id')->references('building_id')->on('buildings')->onDelete('CASCADE')->onUpdate('CASCADE');  
            $table->string('emp_name',200);
            $table->string('emp_designation',200);
            $table->string('periode_code',8);
            $table->decimal('emp_amount',20,3); 
            $table->dateTime('emp_issue_date')->format("yyyy-MM-dd h:m:s");
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     *
     * @return void
     */
    public function down()
    {
        Schema::dropIfExists('employee_salary_setups');
    }
}
