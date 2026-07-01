<?php

namespace App\Http\Controllers;

use App\Models\Goal;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Auth;
use Illuminate\Validation\Rule;

class GoalController extends Controller
{
    // ─────────────────────────────────────────
    // GET /api/goals
    // Liste tous les rituels de l'utilisateur
    // ─────────────────────────────────────────
    public function index(): JsonResponse
    {
        $goals = Goal::where('user_id', Auth::id())
            ->orderByRaw("FIELD(status, 'active', 'completed')")
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json($goals);
    }

    // ─────────────────────────────────────────
    // POST /api/goals
    // Créer un nouveau rituel
    // Body: { title, object_type, xp_value, frequency, deadline? }
    // ─────────────────────────────────────────
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'title'       => 'required|string|max:255',
            'object_type' => 'required|string|max:10',   
            'xp_value'    => 'required|integer|min:10|max:100',
            'frequency'   => [
                'required',
                Rule::in(['daily', 'triweekly', 'weekly', 'once']),
            ],
            'deadline'    => 'nullable|date|after:today',
        ]);

        $goal = Goal::create([
            'user_id'     => Auth::id(),
            'title'       => $validated['title'],
            'object_type' => $validated['object_type'],
            'xp_value'    => $validated['xp_value'],
            'frequency'   => $validated['frequency'],
            'deadline'    => $validated['deadline'] ?? null,
            'status'      => 'active',
            'progress'    => 0,
        ]);

        return response()->json($goal, 201);
    }

    // ─────────────────────────────────────────
    // PATCH /api/goals/{id}
    // Mettre à jour le statut (toggle complet/actif)
    // Body: { status, progress }
    // ─────────────────────────────────────────
    public function update(Request $request, int $id): JsonResponse
    {
        $goal = Goal::where('id', $id)
            ->where('user_id', Auth::id())
            ->firstOrFail();

        $validated = $request->validate([
            'status'   => ['required', Rule::in(['active', 'completed'])],
            'progress' => 'required|integer|min:0|max:100',
        ]);

        $goal->update($validated);

        // Si le goal passe à "completed", on enregistre le timestamp
        if ($validated['status'] === 'completed' && is_null($goal->completed_at)) {
            $goal->update(['completed_at' => now()]);
        }

        // Si on repasse à "active", on remet completed_at à null
        if ($validated['status'] === 'active') {
            $goal->update(['completed_at' => null]);
        }

        return response()->json($goal);
    }

    // ─────────────────────────────────────────
    // DELETE /api/goals/{id}
    // Supprimer un rituel
    // ─────────────────────────────────────────
    public function destroy(int $id): JsonResponse
    {
        $goal = Goal::where('id', $id)
            ->where('user_id', Auth::id())
            ->firstOrFail();

        $goal->delete();

        return response()->json(['message' => 'Rituel supprimé avec succès.']);
    }

    // ─────────────────────────────────────────
    // GET /api/goals/mood
    // Calcule l'état de la chambre (mood, phrase, xp, confort)
    // ─────────────────────────────────────────
    public function mood(): JsonResponse
    {
        $goals = Goal::where('user_id', Auth::id())->get();

        $total    = $goals->count();
        $done     = $goals->where('status', 'completed')->count();
        $totalXp  = $goals->where('status', 'completed')->sum('xp_value');
        $ratio    = $total > 0 ? $done / $total : 0;

        [$mood, $phrase, $comfortLabel] = $this->computeMood($ratio);

        return response()->json([
            'mood'          => $mood,
            'phrase'        => $phrase,
            'comfort_label' => $comfortLabel,
            'xp_total'      => $totalXp,
            'done'          => $done,
            'total'         => $total,
            'ratio'         => round($ratio, 2),
        ]);
    }

    // ─────────────────────────────────────────
    // Helpers privés
    // ─────────────────────────────────────────
    private function computeMood(float $ratio): array
    {
        if ($ratio >= 0.75) {
            return [
                'Motivée',
                '"L\'énergie déborde — ta chambre est prête pour l\'action "',
                'Super confortable',
            ];
        }

        if ($ratio >= 0.5) {
            return [
                'Productive',
                '"Ta chambre respire l\'effort ce soir... continue comme ça "',
                'Bien installé',
            ];
        }

        if ($ratio >= 0.25) {
            return [
                'Tranquille',
                '"Un calme reposant flotte dans ta chambre ce soir "',
                'En ordre',
            ];
        }

        return [
            'Fatiguée',
            '"Ta chambre mérite un peu de repos... tu l\'as bien mérité "',
            'En pagaille',
        ];
    }
}


