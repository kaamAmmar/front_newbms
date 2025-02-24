<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateEmployeeLeaveRequestTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        Schema::create('employee_leave_request', function (Blueprint $table) {
            $table->increments('leave_id');
            $table->unsignedInteger('user_id');
            $table->foreign('user_id')->references('user_id')->on('users')->onDelete('CASCADE')->onUpdate('CASCADE');
            $table->dateTime('leave_from')->format("yyyy-MM-dd h:m:s");
            $table->dateTime('leave_to')->format("yyyy-MM-dd h:m:s");
            $table->string('leave_text',500);
            $table->unsignedInteger('leave_by_id')->nullable();
            $table->string('leave_status',50);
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
        Schema::dropIfExists('employee_leave_request');
    }
}
