<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
   public function up() {
    Schema::table('goals', function (Blueprint $table) {
        $table->string('category')->default('other'); // ex: 'study', 'health', 'reading'
        $table->integer('streak')->default(0); // Nombre de jours consécutifs
        $table->date('last_completed_at')->nullable();
    });
}
    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('goals', function (Blueprint $table) {
            //
        });
    }
};
