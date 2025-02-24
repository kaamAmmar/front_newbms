<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Carbon;


class CreateComplainsTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
      
        Schema::create('complains', function (Blueprint $table) {
            $table->increments('compl_id');
            $table->unsignedInteger('building_id');
            $table->foreign('building_id')->references('building_id')->on('buildings')->onDelete('CASCADE')->onUpdate('CASCADE');
            $table->unsignedInteger('user_id');
            $table->foreign('user_id')->references('user_id')->on('users')->onDelete('CASCADE')->onUpdate('CASCADE');
            $table->string('compl_type',10);
            $table->string('compl_title',200);
            $table->string('compl_description',1000);
            $table->date('compl_date');
            $table->tinyInteger('compl_job_status');
            $table->string('compl_assigned_to',100);
            $table->string('compl_solution',500);
            $table->string('compl_complainBy',100)->nullable();
            $table->json('compl_pictures');
            $table->string('compl_email',100)->nullable();
            $table->string('compl_phone',50)->nullable();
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
        Schema::dropIfExists('complains');
    }
}
