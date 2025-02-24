<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateBillsTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        Schema::create('bills', function (Blueprint $table) {
            $table->increments('bill_id');
            $table->unsignedInteger('building_id');
            $table->foreign('building_id')->references('building_id')->on('buildings')->onDelete('CASCADE')->onUpdate('CASCADE'); 
            $table->string('periode_code',8);
            $table->unsignedInteger('bank_id');
            $table->foreign('bank_id')->references('bank_id')->on('banks')->onDelete('CASCADE')->onUpdate('CASCADE'); 
            $table->string('bill_type',200);
            $table->date('bill_date');
            $table->decimal('bill_total',20);
            $table->string('bill_details',1000);
            $table->timestamp('bill_added_date');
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
        Schema::dropIfExists('bills');
    }
}
