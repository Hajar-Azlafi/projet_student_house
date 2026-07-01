<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('group_typing', function (Blueprint $table) {
            $table->foreignId('group_id')->constrained('groups')->onDelete('cascade');
            $table->foreignId('user_id')->constrained('users')->onDelete('cascade');
            $table->string('user_name');
            $table->timestamp('expires_at');
            $table->primary(['group_id', 'user_id']); // ✅ clé composite unique
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('group_typing');
    }
};