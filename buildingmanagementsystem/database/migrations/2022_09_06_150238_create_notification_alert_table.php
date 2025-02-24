<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateNotificationAlertTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        Schema::create('notification_alert', function (Blueprint $table) {
            $table->increments('notif_Id');
            $table->unsignedInteger('building_id');
            $table->foreign('building_id')->references('building_id')->on('buildings')->onDelete('CASCADE')->onUpdate('CASCADE');
            $table->string('notif_subject',250);
            $table->string('notif_message',5000);
            $table->unsignedInteger('notif_type')->nullable();
            $table->foreign('notif_type')->references('type_id')->on('types')->onDelete('CASCADE')->onUpdate('CASCADE'); 
            $table->string('notif_user_details',5000);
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
        Schema::dropIfExists('notification_alert');
    }
}
