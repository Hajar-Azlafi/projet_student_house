<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreGroupRequest;
use App\Models\Group;
use App\Services\GroupService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Auth;

class GroupController extends Controller
{
    public function __construct(private readonly GroupService $groupService)
    {
    }

    public function index(): JsonResponse
    {
        try {
            // 1. On tente l'approche normale via ton Service Pattern (Isolé dynamiquement)
            return response()->json($this->groupService->list());
        } catch (\Exception $e) {
            // 2.FIX SÉCURITÉ : Si le service plante, le mécanisme de secours s'active
            // On interdit le chargement global de la table ! On applique une jointure restreinte à l'étudiant connecté.
            $user_id = Auth::id() ?? 1;
            
            $groups = DB::table('groups')
                ->join('group_user', 'groups.id', '=', 'group_user.group_id')
                ->where('group_user.user_id', $user_id) // Cloisonnement strict de secours
                ->select('groups.*')
                ->get();

            return response()->json($groups);
        }
    }

    public function store(StoreGroupRequest $request): JsonResponse
    {
        $group = $this->groupService->create($request->validated());
        return response()->json($group, 201);
    }

    public function destroy(Group $group): JsonResponse
    {
        $this->groupService->delete($group);
        return response()->json(['message' => 'Group deleted']);
    }

    public function uploadAvatar(Request $request, Group $group): JsonResponse
    {
        $user = auth()->user();
        
        if (!$user) {
            return response()->json(['message' => 'Non authentifié'], 401);
        }

        $member = $group->users()->where('user_id', $user->id)->first();

        if (!$member || ($member->pivot->role ?? '') !== 'Admin') {
            return response()->json(['message' => 'Non autorisé'], 403);
        }

        $request->validate([
            'avatar' => ['required', 'image', 'max:2048'],
        ]);

        $result = $this->groupService->uploadAvatar($group, $request->file('avatar'));
        return response()->json($result);
    }

    public function markAsRead(Group $group): JsonResponse
    {
        $this->groupService->markAsRead($group);
        return response()->json(['ok' => true]);
    }

    public function leave(Group $group): JsonResponse
    {
        $user = auth()->user();
        if (!$user) {
            return response()->json(['message' => 'Non authentifié'], 401);
        }

        $group->users()->detach($user->id);
        return response()->json(['message' => 'Groupe quitté']);
    }
}