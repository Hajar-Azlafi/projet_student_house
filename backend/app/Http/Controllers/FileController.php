<?php

namespace App\Http\Controllers;

use App\Http\Requests\UploadFileRequest;
use App\Models\File;
use App\Models\Group;
use App\Services\FileService;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;

class FileController extends Controller
{
    public function __construct(private readonly FileService $fileService)
    {
    }

    public function index(Group $group): JsonResponse
    {
        return response()->json($this->fileService->list($group));
    }

    public function store(UploadFileRequest $request): JsonResponse
    {
        $file = $this->fileService->upload(
            $request->validated(),
            $request->file('file'),
        );

        return response()->json($file, 201);
    }

   
    public function download(File $file): StreamedResponse
    {
        return Storage::disk('public')->download($file->path, $file->name);
    }
	
}