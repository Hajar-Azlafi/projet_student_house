<?php

use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\DB;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

// Importation de tous tes contrôleurs
use App\Http\Controllers\AuthController;
use App\Http\Controllers\UserController;
use App\Http\Controllers\TaskController;
use App\Http\Controllers\PlanningController;
use App\Http\Controllers\GoalController;
use App\Http\Controllers\StatisticController;
use App\Http\Controllers\AIController;
use App\Http\Controllers\ForgotPasswordController;

// Contrôleurs pour la partie Espace Collaboratif / Groupes (Temps réel)
use App\Http\Controllers\GroupController;
use App\Http\Controllers\MemberController;
use App\Http\Controllers\MessageController;
use App\Http\Controllers\FileController;
use App\Http\Controllers\TypingController;

/*
|--------------------------------------------------------------------------
| 1. SERVICES SYSTÈME & VALIDATION PUBLIQUE (TEST)
|--------------------------------------------------------------------------
*/

Route::get('/test', function () {
    return response()->json(['ok' => true]);
});

/*
|--------------------------------------------------------------------------
| 2. LOGIQUE D'AUTHENTIFICATION & MOT DE PASSE OUBLIÉ (PUBLIC)
|--------------------------------------------------------------------------
*/

// Connexion et Inscription de l'étudiant
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// Processus de récupération de mot de passe via code à 6 caractères
Route::post('/forgot-password', [ForgotPasswordController::class, 'sendResetLinkEmail']);
Route::post('/reset-password', [ForgotPasswordController::class, 'resetPassword']);

/*
|--------------------------------------------------------------------------
| 3. ROUTES DU FRONTEND PROTÉGÉES PAR SANCTUM (AUTHENTIFICATION ÉTANCHE REQUIRED)
|--------------------------------------------------------------------------
*/

Route::middleware('auth:sanctum')->group(function () {
    
    // Authentification des canaux privés WebSockets pour Laravel Reverb (PFE Espace de Discussion)
    Route::post('/broadcasting/auth', function (Request $request) {
        $channel_name = $request->input('channel_name');
        if (preg_match('/^group\.(\d+)$/', $channel_name, $matches)) {
            return \Illuminate\Broadcasting\Broadcast::validAuthenticationResponse();
        }
        abort(403);
    });

    // --- LOGIQUE DE SESSION USER ---
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/users', [UserController::class, 'index']);
    
    // Infos profil dynamiques selon l'étudiant connecté (Fini l'user::first !)
    Route::get('/user-profile', function () {
        $user = auth()->user(); 
        return response()->json([
            'name' => $user->name,
            'email' => $user->email,
            'specialization' => 'Master RSI - Student House'
        ]);
    });

    // ---  MODULE : ROBOT INTELLIGENT (GARAGE - GEMINI AI) ---
    // Les closures sont nettoyées pour utiliser l'ID dynamique du Token authentifié
    Route::post('/ask-ai', [AIController::class, 'ask']);

    Route::get('/chat-history', function (Request $request) {
        try {
            //  FIX SÉCURITÉ : Récupération dynamique de l'étudiant connecté via le token
            $user_id = Auth::id() ?? $request->input('user_id') ?? 1; 
            
            $history = DB::table('chats')
                ->where('user_id', $user_id)
                ->orderBy('updated_at', 'desc')
                ->get(['id', 'title']);
                
            return response()->json($history, 200);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }
    });

    Route::get('/chats/{id}/messages', function (Request $request, $id) {
        try {
            $user_id = Auth::id() ?? $request->input('user_id') ?? 1;

            // Sécurité RSI complémentaire : On s'assure que ce chat appartient bien à l'utilisateur connecté
            $chat = DB::table('chats')->where('id', $id)->first();
            if (!$chat || $chat->user_id != $user_id) {
                return response()->json(['error' => 'Accès non autorisé.'], 403);
            }

            $messages = DB::table('chat_messages')
                ->where('chat_id', $id)
                ->orderBy('created_at', 'asc')
                ->get();
                
            return response()->json($messages, 200);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }
    });

    /*
    |--------------------------------------------------------------------------
    | MODULE : MONITEUR DE TÂCHES & PLANNING (BUREAU & CUISINE) ---
    |--------------------------------------------------------------------------
    */
    Route::get('/tasks', [TaskController::class, 'index']);
    Route::post('/tasks', [TaskController::class, 'store']);
    Route::put('/tasks/{id}', [TaskController::class, 'update']);
    Route::delete('/tasks/{id}', [TaskController::class, 'destroy']);
    Route::post('/exam-alerts', [TaskController::class, 'examAlerts']);

    Route::post('/generate-planning', [PlanningController::class, 'generate']);
    Route::post('/save-planning', [PlanningController::class, 'save']);
    Route::post('/planning-by-date', [PlanningController::class, 'getByDate']);

    /*
    |--------------------------------------------------------------------------
    | ---  MODULE : STATISTIQUES & FOCUS CHRONOMÈTRE (TOIT) ---
    |--------------------------------------------------------------------------
    */
    Route::get('/statistics', [StatisticController::class, 'index']);
    Route::post('/add-study-time', [StatisticController::class, 'addStudyTime']);

    /*
    |--------------------------------------------------------------------------
    | ---  MODULE : LA CHAMBRE VIRTUELLE GAMIFIÉE ---
    |--------------------------------------------------------------------------
    */
    Route::get('/goals/mood',    [GoalController::class, 'mood']);
    Route::get('/goals',         [GoalController::class, 'index']);
    Route::post('/goals',        [GoalController::class, 'store']);
    Route::patch('/goals/{id}',  [GoalController::class, 'update']);
    Route::delete('/goals/{id}', [GoalController::class, 'destroy']);

    /*
    |--------------------------------------------------------------------------
    | ---  MODULE : SALON COLLABORATIF & ESPACE DE PROJET (HAJAR & SAFIA) ---
    |--------------------------------------------------------------------------
    */
    Route::get('/groups', [GroupController::class, 'index']);
    Route::post('/groups', [GroupController::class, 'store']);
    Route::delete('/groups/{group}', [GroupController::class, 'destroy']);
    Route::post('/groups/{group}/avatar', [GroupController::class, 'uploadAvatar']);
    Route::post('/groups/{group}/read', [GroupController::class, 'markAsRead']);
    Route::post('/groups/{group}/leave', [GroupController::class, 'leave']);

    Route::get('/groups/{group}/members', [MemberController::class, 'index']);

    Route::get('/groups/{group}/messages', [MessageController::class, 'index']);
    Route::post('/messages', [MessageController::class, 'store']);

    Route::get('/groups/{group}/files', [FileController::class, 'index']);
    Route::post('/files', [FileController::class, 'store']);
    Route::get('/files/{file}/download', [FileController::class, 'download']);

    Route::post('/groups/{group}/typing', [TypingController::class, 'update']);
    Route::get('/groups/{group}/typing', [TypingController::class, 'index']);
});

/*
|--------------------------------------------------------------------------
| 4. REQUÊTES DE TÉLÉCHARGEMENT ET D'ACCÈS AUX FICHIERS DU STOCKAGE (PUBLIC)
|--------------------------------------------------------------------------
*/

Route::get('/groups/{group}/avatar-image', function (\App\Models\Group $group) {
    if (!$group->avatar) abort(404, 'No avatar');

    $publicPath = public_path('storage/' . $group->avatar);
    $privatePath = storage_path('app/public/' . $group->avatar);
    $directPath = storage_path('app/' . $group->avatar);

    $path = file_exists($publicPath) ? $publicPath : (file_exists($privatePath) ? $privatePath : (file_exists($directPath) ? $directPath : null));
    if (!$path) abort(404, 'Avatar file not found on disk');

    return response()->file($path, [
        'Access-Control-Allow-Origin' => '*',
        'Cache-Control' => 'public, max-age=86400',
    ]);
});

Route::get('/files/{file}/serve', function (\App\Models\File $file) {
    $publicPath  = public_path('storage/' . $file->path);
    $privatePath = storage_path('app/public/' . $file->path);
    $directPath  = storage_path('app/' . $file->path);

    $path = file_exists($publicPath) ? $publicPath : (file_exists($privatePath) ? $privatePath : (file_exists($directPath) ? $directPath : null));
    if (!$path) abort(404, 'File not found on disk');

    return response()->file($path, [
        'Access-Control-Allow-Origin' => '*',
    ]);
});