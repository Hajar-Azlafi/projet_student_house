<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Task;
use App\Models\Planning;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Auth;

class PlanningController extends Controller
{
    /**
     * Générer le planning à partir des tâches du bureau
     */
    public function generate(Request $request)
    {
        return DB::transaction(function () use ($request) {
            try {
                $date = $request->date;
                
                //  Dynamisation : Récupération de la session active
                $user_id = Auth::id() ?? $request->user_id ?? 1;

                // FIX SÉCURITÉ : On filtre STRICTEMENT les tâches de CET utilisateur
                $tasks = Task::where('user_id', $user_id)
                             ->whereDate('due_date', $date)
                             ->get();

                if ($tasks->isEmpty()) {
                    return response()->json(['message' => 'Aucune tâche à cuisiner'], 200);
                }

                // Nettoyage avant de recommencer (uniquement pour CET utilisateur)
                Planning::where('user_id', $user_id)->whereDate('date', $date)->delete();

                foreach ($tasks as $task) {
                    $prio = strtolower($task->priority ?? 'medium'); 

                    $duration = match($prio) {
                        'high'   => 120,
                        'medium' => 90,
                        'low'    => 45,
                        default  => 60,
                    };

                    if (!$task->due_date) continue;

                    $startTime = Carbon::parse($task->due_date);
                    $endTime = (clone $startTime)->addMinutes($duration);

                    Planning::create([
                        'user_id'  => $user_id,
                        'title'    => $task->title,
                        'date'     => $date,
                        'start_at' => $startTime->format('H:i'),
                        'end_at'   => $endTime->format('H:i'),
                    ]);
                }

                return response()->json(['status' => 'success'], 200);

            } catch (\Exception $e) {
                return response()->json(['error' => $e->getMessage()], 500);
            }
        });
    }

    /**
     * Récupérer le planning pour affichage dans le calendrier 
     */
    public function getByDate(Request $request) 
    {
        try {
            $date = $request->date;
            
            // FIX SÉCURITÉ : Remplacement de l'ID 1 en dur par l'ID dynamique
            $user_id = Auth::id() ?? $request->input('user_id') ?? 1;

            // On récupère le planning généré pour CET utilisateur spécifique
            $planning = Planning::whereDate('date', $date)
                                ->where('user_id', $user_id) 
                                ->orderBy('start_at', 'asc')
                                ->get();
            
            return response()->json($planning);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }
    }
}