<?php

use Illuminate\Support\Facades\Broadcast;

Broadcast::channel('App.Models.User.{id}', function ($user, $id) {
    return (int) $user->id === (int) $id;
});

// ✅ Canal public pour les messages du groupe
Broadcast::channel('group.{id}', function ($user, $id) {
    
    return auth()->check();
});

