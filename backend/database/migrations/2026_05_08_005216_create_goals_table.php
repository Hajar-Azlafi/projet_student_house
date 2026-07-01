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
    Schema::create('goals', function (Blueprint $table) {
      $table->id();
     $table->foreignId('user_id')->constrained()->onDelete('cascade');
     $table->string('title');
     $table->string('object_type', 10)->default('📦'); // emoji de l'objet
     $table->integer('xp_value')->default(30);
     $table->enum('frequency', ['daily','triweekly','weekly','once'])->default('daily');
     $table->enum('status', ['active','completed'])->default('active');
     $table->integer('progress')->default(0);
     $table->date('deadline')->nullable();
     $table->timestamp('completed_at')->nullable();
     $table->timestamps();
   });
}
    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('goals');
    }
};
