<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreatePeriodesTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        Schema::create('periodes', function (Blueprint $table) {
            $table->increments('periode_id');
            $table->string("periode_year");
            $table->string('periode_periodicity');
            $table->string("periode_rang");
            $table->date("periode_startdate");
            $table->date("periode_enddate");
            $table->string("periode_code");
            $table->string("periode_libelle");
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
        Schema::table('periodes', function (Blueprint $table) {
            $table->dropForeign(['type_id']);
        });
    }
}
