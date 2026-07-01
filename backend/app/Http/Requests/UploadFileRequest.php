<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UploadFileRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'group_id' => ['required', 'integer', 'exists:groups,id'],
            // max:20480 = 20 MB — ajuste selon tes besoins
            'file'     => ['required', 'file', 'max:20480'],
        ];
    }
}