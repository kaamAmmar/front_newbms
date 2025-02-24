<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateChatsTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        Schema::create('chats', function (Blueprint $table) {
            $table->id();
            $table->unsignedInteger('senderId')->nullable();
            $table->foreign('senderId')->references('user_id')->on('users')->onDelete('set null');
            $table->unsignedInteger('userId')->nullable();
            $table->foreign('userId')->references('user_id')->on('users')->onDelete('set null');
            $table->text('message',1000);
            $table->integer('unseenMsgs');
            $table->datetime('time');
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
        Schema::dropIfExists('chats');
    }
}
