<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\Auth; //pour la gestion d'authentification

class AIController extends Controller
{
    public function ask(Request $request) 
    {
        try {
            // Sécurité : S'assurer de lire le JSON correctement
            $prompt = $request->json('prompt') ?? $request->input('prompt');
            $chatId = $request->json('chat_id') ?? $request->input('chat_id');
            
            $apiKey = config('services.gemini.key');
            
            // DYNAMISATION DE L'USER ID
            // On cherche d'abord si Flutter envoie l'ID, sinon on prend l'user authentifié par Token, avec un fallback à 1
           $user_id = Auth::id() ?? $request->json('user_id') ?? 1;

            // Si le prompt est vide, on arrête tout de suite avec une erreur claire
            if (empty($prompt)) {
                return response()->json(['answer' => "Erreur : Le texte de la question est vide."], 400);
            }

            // En entrée, si chat_id vaut 0, "" ou "null", on le passe à null
            if (!$chatId || $chatId == 'null') {
                $chatId = null;
            }

            // 1. Logique de Session (Chat) - Liée à l'user dynamique !
            if (is_null($chatId)) {
                $title = Str::limit($prompt, 35, '...');
                $chatId = DB::table('chats')->insertGetId([
                    'user_id'    => $user_id, // Stocké sur le bon compte utilisateur
                    'title'      => $title,
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);
            }

            // 2. Sauvegarde du message Utilisateur
            DB::table('chat_messages')->insert([
                'chat_id'    => $chatId,
                'role'       => 'user',
                'text'       => $prompt,
                'created_at' => now(),
                'updated_at' => now(),
            ]);

            // 3. Appel de l'API Gemini
            
                $url = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=" . $apiKey;

                $response = Http::withHeaders([
               'Content-Type' => 'application/json',
                ])->post($url, [
                'contents' => [
             [
            'parts' => [
                ['text' => $prompt]
            ]
              ]
          ]
          ]);

            if ($response->failed()) {
                return response()->json(['answer' => "Erreur de communication avec l'API Gemini standard."], 400);
            }

            $resJson = $response->json();
            $aiAnswer = $resJson['candidates'][0]['content']['parts'][0]['text'] ?? "Je n'ai pas pu générer de réponse.";

            // 4. Sauvegarde de la réponse de l'IA
            DB::table('chat_messages')->insert([
                'chat_id'    => $chatId,
                'role'       => 'ai',
                'text'       => $aiAnswer,
                'created_at' => now(),
                'updated_at' => now(),
            ]);

            // Actualiser le timestamp du chat pour le tri
            DB::table('chats')->where('id', $chatId)->update(['updated_at' => now()]);

            // Incrémentation des statistiques sur l'user dynamique !
            DB::table('statistics')->updateOrInsert(
                ['user_id' => $user_id], // Modifie les stats du bon étudiant
                ['messages_sent' => DB::raw('messages_sent + 1'), 'updated_at' => now()]
            );

            return response()->json([
                'chat_id' => $chatId,
                'answer'  => $aiAnswer
            ], 200);

        } catch (\Exception $e) {
            return response()->json(['answer' => "Erreur Interne : " . $e->getMessage()], 500);
        }
    }
}