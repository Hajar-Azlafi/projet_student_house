<?php

namespace App\Services;

use App\Models\Group;
use App\Models\User;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Auth;

class GroupService
{
    public function list(): Collection
    {
        // DYNAMISATION MULTI-UTILISATEUR : Récupération via le Token Sanctum
        $user = auth()->user();

        if (!$user) {
            return collect([]);
        }

        //  CLOISONNEMENT : On n'extrait que les groupes où l'étudiant est inscrit (Relation Many-to-Many)
        $groups = $user->groups()
            ->withCount('users as members_count')
            ->with(['messages' => fn ($query) => $query->latest()->limit(1)])
            ->latest()
            ->get();

        return $groups->map(fn (Group $group) => $this->toListPayload($group));
    }

    public function create(array $payload): array
    {
        $owner = $this->resolveActor();
        $memberIds = collect($payload['members'] ?? [])
            ->map(fn ($id) => (int) $id)
            ->filter()
            ->unique()
            ->values();

        if ($owner !== null) {
            $memberIds = $memberIds->reject(fn (int $id) => $id === $owner->id)->values();
        }

        $group = Group::query()->create([
            'name'        => $payload['name'],
            'description' => $payload['description'] ?? '',
            'owner_id'    => $owner?->id,
        ]);

        if ($memberIds->isNotEmpty()) {
            $group->users()->attach($memberIds->all());
        }

        if ($owner !== null) {
            $group->users()->syncWithoutDetaching([
                $owner->id => ['role' => 'Admin', 'last_read_at' => now()],
            ]);
        }

        $group->loadCount('users as members_count');

        return $this->toListPayload($group);
    }

    // Marque les messages comme lus pour l'utilisateur connecté
    public function markAsRead(Group $group): void
    {
        $user = auth()->user();
        if (!$user) return;

        $group->users()->updateExistingPivot($user->id, [
            'last_read_at' => now(),
        ]);
    }

    public function uploadAvatar(Group $group, UploadedFile $file): array
    {
        if ($group->avatar) {
            Storage::disk('public')->delete($group->avatar);
        }

        $path = $file->store("group_avatars/{$group->id}", 'public');
        $group->update(['avatar' => $path]);
        $group->loadCount('users as members_count');

        return $this->toListPayload($group);
    }

    public function delete(Group $group): void
    {
        if ($group->avatar) {
            Storage::disk('public')->delete($group->avatar);
        }
        $group->delete();
    }

    public function members(Group $group): Collection
    {
        return $group->users()
            ->select('users.id', 'users.name')
            ->get()
            ->map(function (User $user) {
                return [
                    'id'              => $user->id,
                    'name'            => $user->name,
                    'role'            => $user->pivot->role ?? 'Member',
                    'is_admin'        => ($user->pivot->role ?? '') === 'Admin',
                    'is_current_user' => $user->id === auth()->id(),
                ];
            });
    }

    private function resolveActor(): ?User
    {
        return auth()->user();
    }

    private function toListPayload(Group $group): array
    {
        $latestMessage = $group->messages->first();
        $lastActivity  = optional($latestMessage?->created_at ?? $group->updated_at)
            ->toIso8601String();

        $currentUserId = auth()->id();

        // Utilise last_read_at dédié au lieu de updated_at
        $pivot = $group->users()
            ->where('users.id', $currentUserId)
            ->first()?->pivot;

        // Quand last_read_at est NULL pour les anciens enregistrements, on considère
        // que l'utilisateur a déjà consulté l'historique existant.
        $lastReadAt = $pivot?->last_read_at ?? now();

        // Ne compte que les messages des AUTRES utilisateurs non lus
        $unreadCount = $group->messages()
            ->where('user_id', '!=', $currentUserId) // exclut ses propres messages
            ->when(
                $lastReadAt !== null,
                fn ($q) => $q->where('created_at', '>', $lastReadAt),
                fn ($q) => $q 
            )
            ->count();

        return [
            'id'            => $group->id,
            'name'          => $group->name,
            'description'   => $group->description,
            'members_count' => $group->members_count ?? $group->users()->count(),
            'last_message'  => $latestMessage?->content ?? '',
            'last_activity' => $lastActivity,
            'unread_count'  => $unreadCount,
            'avatar_url'    => $group->avatar
                ? url("/api/groups/{$group->id}/avatar-image")
                : null,
            'is_admin'      => $group->owner_id === $currentUserId,
        ];
    }
}