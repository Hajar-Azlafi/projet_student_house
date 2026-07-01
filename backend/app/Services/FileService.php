<?php

namespace App\Services;

use App\Models\File;
use App\Models\Group;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Collection;
use Illuminate\Support\Str;

class FileService
{
    public function list(Group $group): Collection
    {
        return File::query()
            ->with('user:id,name')
            ->where('group_id', $group->id)
            ->latest()
            ->get()
            ->map(fn(File $file) => $this->toPayload($file));
    }

    public function upload(array $payload, UploadedFile $uploadedFile): array
    {
        $user = auth()->user();

        // Sauvegarde dans storage/app/public/group_files/{group_id}/
        $path = $uploadedFile->store("group_files/{$payload['group_id']}", 'public');

        // Taille lisible
        $bytes = $uploadedFile->getSize();
        $size  = $this->formatSize($bytes);

        $file = File::query()->create([
            'group_id' => (int) $payload['group_id'],
            'user_id'  => $user?->id,
            'name'     => $uploadedFile->getClientOriginalName(),
            'size'     => $size,
            'type'     => $this->detectType($uploadedFile->getClientOriginalName()),
            'path'     => $path,
        ]);

        $file->load('user:id,name');

        return $this->toPayload($file);
    }

    // ─── helpers ────────────────────────────────────────────────────────────

    private function toPayload(File $file): array
    {
        return [
            'id'          => $file->id,
            'name'        => $file->name,
            'size'        => $file->size,
            'type'        => $file->type,
            'path'        => $file->path,
            'url' => $file->path
            ? url("/api/files/{$file->id}/serve")
            : null,
            'uploaded_by' => $file->user?->name ?? 'Inconnu',
            'created_at'  => $file->created_at?->toIso8601String(),
        ];
    }

    private function detectType(string $filename): string
    {
        $ext = Str::lower(pathinfo($filename, PATHINFO_EXTENSION));

        return match ($ext) {
            'pdf'                          => 'pdf',
            'png', 'jpg', 'jpeg', 'gif', 'webp' => 'image',
            'doc', 'docx'                  => 'doc',
            default                        => 'other',
        };
    }

    private function formatSize(int $bytes): string
    {
        if ($bytes < 1024)       return "{$bytes} B";
        if ($bytes < 1048576)    return round($bytes / 1024, 1) . ' KB';
        return round($bytes / 1048576, 1) . ' MB';
    }
}