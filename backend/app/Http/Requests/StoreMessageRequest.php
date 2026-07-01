<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreMessageRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'group_id'  => ['required', 'integer', 'exists:groups,id'],
            'content'   => ['required', 'string', 'max:5000'],
            'type'      => ['sometimes', 'string', 'in:text,file,image'],
            'file_name' => ['sometimes', 'nullable', 'string', 'max:255'],
            'file_id'   => ['sometimes', 'nullable', 'integer', 'exists:files,id'], 
        ];
    }
}