<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateSettingsTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        Schema::create('settings', function (Blueprint $table) {
            $table->id();
            $table->unsignedInteger('currency_id');
            $table->foreign('currency_id')->references('currency_id')->on('currencies')->onDelete('CASCADE')->onUpdate('CASCADE');

            $table->string('sett_lang',5)->nullable();
            $table->char('sett_thousand_separator',1)->nullable();
            $table->string('sett_mail_protocol',20)->nullable();
            $table->string('sett_super_admin_image',350)->nullable();
            $table->date('sett_date_format')->nullable();
            $table->string('sett_smtp_hostname', 250)->nullable();
            $table->string('sett_smtp_username', 250)->nullable();
            $table->string('sett_smtp_password', 250)->nullable();
            $table->string('sett_smtp_port', 10)->nullable();
            $table->string('sett_smtp_secure', 10)->nullable();
            $table->string('sett_cat_username', 50)->nullable();
            $table->string('sett_cat_password', 100)->nullable();
            $table->string('sett_cat_apikey', 100)->nullable();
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
        Schema::dropIfExists('settings');
    }
}
