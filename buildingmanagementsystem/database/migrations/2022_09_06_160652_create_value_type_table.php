<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateValueTypeTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        Schema::create('value_type', function (Blueprint $table) {
            $table->increments('valtype_id');
            $table->string('type_code',20);
            $table->string('valtype_value',20);
            $table->string('valtype_lib',20);
            $table->string('valtype_system',20);

        });
    }

    /**
     * Reverse the migrations.
     *
     * @return void
     */
    public function down()
    {
        Schema::dropIfExists('value_type');
    }
}
