<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
   public function up(): void
{
    Schema::create('tasks', function (Blueprint $table) {
        $table->id();
        
        // ⭐ AJOUTE CES DEUX LIGNES :
        $table->foreignId('user_id')->constrained()->onDelete('cascade'); // La clé étrangère
        $table->dateTime('due_date')->nullable(); // La date d'échéance
        
        $table->string('title');
        $table->string('priority')->default('MEDIUM');
        $table->string('status')->default('pending'); // On peut le mettre ici direct
        $table->timestamps();
    });
}
    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('tasks');
    }
};
