<?php

namespace App\Http\Controllers;

use App\Events\MessageSent;
use App\Http\Requests\StoreMessageRequest;
use App\Models\Group;
use App\Services\ChatService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class MessageController extends Controller
{
    public function __construct(
        private readonly ChatService $chatService
    ) {}

    public function index(Group $group, Request $request): JsonResponse
    {
        $afterId = $request->query('after_id');

        return response()->json(
            $this->chatService->listMessages(
                $group,
                $afterId !== null ? (int) $afterId : null,
            )
        );
    }

    public function store(\App\Http\Requests\StoreMessageRequest $request): \Illuminate\Http\JsonResponse
{
    try {
        // 1. Enregistrement du message via le ChatService
        $message = $this->chatService->sendMessage(
            $request->validated()
        );

        $user = auth()->user();

        if ($user) {
            // 2. Mise à jour du timestamp de la relation de groupe
            $user->groups()->updateExistingPivot(
                $message->group_id,
                ['updated_at' => now()]
            );

            //  FIX MULTI-UTILISATEUR & GAMIFICATION : Incrémentation sécurisée des stats pour le Salon
            $statsExist = \Illuminate\Support\Facades\DB::table('statistics')
                ->where('user_id', $user->id)
                ->exists();

            if ($statsExist) {
                \Illuminate\Support\Facades\DB::table('statistics')
                    ->where('user_id', $user->id)
                    ->increment('messages_sent');
            } else {
                \Illuminate\Support\Facades\DB::table('statistics')->insert([
                    'user_id' => $user->id,
                    'tasks_completed' => 0,
                    'study_minutes' => 0,
                    'messages_sent' => 1,
                    'created_at' => now(),
                    'updated_at' => now()
                ]);
            }
        }

        // 3. Diffusion asynchrone WebSockets Reverb (sécurisée en cas de coupure)
        try {
            broadcast(new \App\Events\MessageSent($message))->toOthers();
        } catch (\Exception $webSocketException) {
            \Illuminate\Support\Facades\Log::warning("Reverb non joignable : " . $webSocketException->getMessage());
        }

        // 4. Retour de la charge utile (Payload) au format JSON attendu par Flutter
        return response()->json($this->chatService->toPayload($message), 201);

    } catch (\Exception $globalException) {
        // En cas de bug persistant, cela écrira l'erreur exacte dans storage/logs/laravel.log au lieu de masquer le problème
        \Illuminate\Support\Facades\Log::error("Erreur store message : " . $globalException->getMessage());
        return response()->json(['error' => 'Erreur interne du serveur : ' . $globalException->getMessage()], 500);
    }
}
}