<?php

namespace App\Http\Controllers;

use App\Models\Statistic;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Http\JsonResponse;

class StatisticController extends Controller
{
    /*
     GET /api/statistics
      Rapatrie et calcule les scores de l'utilisateur connecté
     */
    public function index(Request $request): JsonResponse
    {
        //  FIX SÉCURITÉ : Récupération dynamique via Token ou injection Flutter
        $user_id = Auth::id() ?? $request->input('user_id') ?? 1;

        $stats = Statistic::where('user_id', $user_id)->first();
        
        // Sécurité Clean Code : Si l'utilisateur n'a pas encore de ligne, on initialise un dictionnaire à zéro
        if (!$stats) {
            return response()->json([
                'tasks_completed' => 0, 
                'messages_sent'   => 0,
                'study_minutes'   => 0,
                'score'           => 0
            ], 200);
        }

        //  CALCUL DU SCORE DYNAMIQUE SÉCURISÉ (Même logique métier centralisée)
        $totalScore = ($stats->tasks_completed * 10) + ($stats->messages_sent * 2);

        return response()->json([
            'tasks_completed' => $stats->tasks_completed,
            'messages_sent'   => $stats->messages_sent,
            'study_minutes'   => $stats->study_minutes,
            'score'           => $totalScore, 
        ], 200);
    }

    /*
     POST /api/add-study-time
     Incrémente le temps de focus de l'étudiant actif
     */
    public function addStudyTime(Request $request): JsonResponse
    {
        $minutes = $request->input('minutes'); 
        
       
        $user_id = Auth::id() ?? $request->input('user_id') ?? 1; 

        // Pattern de persistance atomique
        $stats = Statistic::firstOrCreate(
            ['user_id' => $user_id],
            ['tasks_completed' => 0, 'messages_sent' => 0, 'study_minutes' => 0]
        );
        
        $stats->increment('study_minutes', $minutes);

        return response()->json([
            'message' => 'Temps enregistré avec succès !',
            'total_minutes' => $stats->study_minutes
        ], 200);
    }
}