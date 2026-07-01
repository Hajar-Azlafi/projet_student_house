<?php

namespace App\Http\Controllers;

use App\Models\Group;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class TypingController extends Controller
{
    // POST /api/groups/{group}/typing
    public function update(Request $request, Group $group): JsonResponse
    {
        $user = auth()->user();

        if ($request->boolean('is_typing')) {
            DB::table('group_typing')->upsert(
                [
                    'group_id'   => $group->id,
                    'user_id'    => $user->id,
                    'user_name'  => $user->name,
                    'expires_at' => now()->addSeconds(5),
                ],
                ['group_id', 'user_id'], // clés uniques
                ['user_name', 'expires_at']
            );
        } else {
            DB::table('group_typing')
                ->where('group_id', $group->id)
                ->where('user_id', $user->id)
                ->delete();
        }

        return response()->json(['ok' => true]);
    }

    // GET /api/groups/{group}/typing
    public function index(Group $group): JsonResponse
    {
        // Supprime les entrées expirées puis retourne les actives
        DB::table('group_typing')
            ->where('expires_at', '<', now())
            ->delete();

        $typing = DB::table('group_typing')
            ->where('group_id', $group->id)
            ->select('user_id as id', 'user_name as name')
            ->get();

        return response()->json($typing);
    }
}