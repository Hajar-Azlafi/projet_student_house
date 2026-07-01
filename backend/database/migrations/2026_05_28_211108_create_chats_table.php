<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('chats', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('user_id'); // Identifiant de l'étudiant
            $table->string('title'); // Titre automatique de la discussion
            $table->timestamps(); // create_at et updated_at
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('chats');
    }
};