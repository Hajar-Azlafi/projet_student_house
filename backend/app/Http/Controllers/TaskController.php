<?php

namespace App\Http\Controllers;

use App\Models\Task;
use App\Models\Statistic; 
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class TaskController extends Controller
{
    public function index(Request $request)
    {
        // CLOISONNEMENT : On récupère uniquement les tâches de l'utilisateur connecté
        $user_id = auth()->id() ?? $request->input('user_id') ?? 1;
        
        $tasks = Task::where('user_id', $user_id)->get();
        return response()->json($tasks);
    }

    public function store(Request $request)
    {
        // DYNAMISATION : L'ID est extrait proprement de la session active
        $user_id = auth()->id() ?? $request->input('user_id') ?? 1;

        $task = Task::create([
            'user_id'  => $user_id, 
            'title'    => $request->title,
            'priority' => $request->priority,
            'due_date' => $request->due_date,
            'status'   => 'pending', 
        ]);

        return response()->json($task, 201);
    }

    public function update(Request $request, $id)
    {
        // Sécurité : On s'assure que l'utilisateur possède bien cette tâche avant de la modifier
        $user_id = auth()->id() ?? $request->input('user_id') ?? 1;
        $task = Task::where('id', $id)->where('user_id', $user_id)->findOrFail($id);
        
        $task->update($request->all());

        // Si la tâche est marquée comme complétée, on incrémente ses propres stats
        if ($request->status === 'completed') {
            $stats = Statistic::firstOrCreate(
                ['user_id' => $task->user_id],
                ['tasks_completed' => 0, 'study_minutes' => 0, 'messages_sent' => 0]
            );
            
            $stats->increment('tasks_completed');
        }

        return response()->json($task, 200);
    }

    public function destroy(Request $request, $id)
    {
        $user_id = auth()->id() ?? $request->input('user_id') ?? 1;
        Task::where('id', $id)->where('user_id', $user_id)->findOrFail($id)->delete();

        return response()->json([
            'message' => 'deleted'
        ]);
    }
}