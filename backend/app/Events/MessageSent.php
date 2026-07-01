<?php

namespace App\Events;

use App\Models\Message;
use Illuminate\Broadcasting\Channel;
use Illuminate\Broadcasting\InteractsWithSockets;
use Illuminate\Contracts\Broadcasting\ShouldBroadcast;
use Illuminate\Foundation\Events\Dispatchable;
use Illuminate\Queue\SerializesModels;

class MessageSent implements ShouldBroadcast
{
    use Dispatchable, InteractsWithSockets, SerializesModels;

    public $message;

    public function __construct(Message $message)
    {
        $this->message = $message;
    }

    public function broadcastOn(): array
    {
        return [
            new Channel('group.' . $this->message->group_id),
        ];
    }

    public function broadcastAs(): string
    {
        return 'message.sent';
    }

    public function broadcastData(): array
    {
        // Format file URL if file exists
        $fileUrl = null;
        if ($this->message->file_id) {
            $fileUrl = url("/api/files/{$this->message->file_id}/serve");
        }

        return [
            'id'              => $this->message->id,
            'group_id'        => $this->message->group_id,
            'user_id'         => $this->message->user_id,
            'user'            => $this->message->user,
            'content'         => $this->message->content,
            'type'            => $this->message->type,
            'file_name'       => $this->message->file_name,
            'file_url'        => $fileUrl,
            'is_current_user' => $this->message->user_id === auth()->id(),
            'created_at'      => $this->message->created_at,
        ];
    }
}