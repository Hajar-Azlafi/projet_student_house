<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;
use Carbon\Carbon;

class ForgotPasswordController extends Controller
{
    /**
     * 1. Demande de réinitialisation : Génère le jeton
     */
    public function sendResetLinkEmail(Request $request)
    {
        $request->validate([
            'email' => 'required|email|exists:users,email',
        ], [
            'email.exists' => "Cet e-mail n'est pas inscrit dans Student House."
        ]);

        $email = $request->email;
        
        // Génération d'un token sécurisé unique de 6 chiffres ou chaîne alpha-numérique
        // Pour une app mobile/web, un code à 6 chiffres est souvent idéal !
        $token = strtoupper(Str::random(6)); 

        // Nettoyer les anciens tokens de cet e-mail pour éviter les doublons
        DB::table('password_reset_tokens')->where('email', $email)->delete();

        // Insérer le nouveau token avec un timestamp de création
        DB::table('password_reset_tokens')->insert([
            'email' => $email,
            'token' => Hash::make($token), // On le hache par sécurité RSI
            'created_at' => now()
        ]);

        // NOTE POUR TON PFE : En production, tu utiliserais Mail::to($email)->send(...)
        // Pour tes tests locaux sans serveur SMTP, on renvoie directement le code dans le JSON !
        return response()->json([
            'status' => 'success',
            'message' => 'Code de réinitialisation généré avec succès.',
            'debug_code' => $token //  Très pratique pour tester tout de suite dans Flutter Web !
        ], 200);
    }

    /**
     * 2. Validation du jeton et modification du mot de passe
     */
    public function resetPassword(Request $request)
    {
        $request->validate([
            'email' => 'required|email|exists:users,email',
            'token' => 'required',
            'password' => 'required|min:6|confirmed', // Demande 'password_confirmation' dans Flutter
        ]);

        // Récupérer le jeton en base de données
        $record = DB::table('password_reset_tokens')->where('email', $request->email)->first();

        if (!$record) {
            return response()->json(['error' => 'Aucune demande en cours pour cet e-mail.'], 400);
        }

        // Vérifier si le token a expiré (ex: valide pendant 1 heure)
        $expiresAt = Carbon::parse($record->created_at)->addMinutes(60);
        if (now()->greaterThan($expiresAt)) {
            DB::table('password_reset_tokens')->where('email', $request->email)->delete();
            return response()->json(['error' => 'Le code a expiré.'], 400);
        }

        // Vérifier si le token est correct
        if (!Hash::check($request->token, $record->token)) {
            return response()->json(['error' => 'Code de réinitialisation invalide.'], 400);
        }

        // Mettre à jour le mot de passe de l'utilisateur
        $user = User::where('email', $request->email)->first();
        $user->password = Hash::make($request->password);
        $user->save();

        // Supprimer le token utilisé
        DB::table('password_reset_tokens')->where('email', $request->email)->delete();

        return response()->json([
            'status' => 'success',
            'message' => 'Ton mot de passe a été modifié avec succès !'
        ], 200);
    }
}