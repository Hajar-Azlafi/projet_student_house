<?php

namespace App\Services;

use App\Models\File;
use App\Models\Group;
use App\Models\Message;
use App\Events\MessageSent;
use App\Models\User;
use Illuminate\Support\Collection;

class ChatService
{
    public function listMessages(Group $group, ?int $afterId = null): Collection
    {
        $query = Message::query()
            ->with('user:id,name')
            ->where('group_id', $group->id)
            ->oldest();

        if ($afterId !== null) {
            $query->where('id', '>', $afterId);
        }

        return $query->get()
            ->map(fn (Message $message) => $this->toPayload($message));
    }

    // Now returns the created Message model so Events expecting Message work correctly
    public function sendMessage(array $payload): Message
    {
        $sender = auth()->user() ?: User::query()->first();

        $message = Message::query()->create([
            'group_id'  => (int) $payload['group_id'],
            'user_id'   => $sender?->id,
            'content'   => $payload['content'],
            'type'      => $payload['type'] ?? 'text',
            'file_name' => $payload['file_name'] ?? null,
            'file_id'   => $payload['file_id'] ?? null,
            'status'    => 'sent', // statut initial
        ]);

        // eager-load the user relation for downstream serialization
        $message->load('user:id,name');

        return $message;
    }

    public function toPayload(Message $message): array
    {
        $fileUrl = null;
        if ($message->file_id) {
            $file = File::find($message->file_id);
            $fileUrl = $file?->id ? url("/api/files/{$file->id}/serve") : null;
        }

        return [
            'id'              => $message->id,
            'group_id'        => $message->group_id,
            'user_id'         => $message->user_id,
            'user'            => $message->user,
            'content'         => $message->content,
            'type'            => $message->type,
            'file_name'       => $message->file_name,
            'file_url'        => $fileUrl,
            'status'          => $message->status ?? 'sent', 
            'is_current_user' => $message->user_id === auth()->id(),
            'created_at'      => $message->created_at,
        ];
    }
}