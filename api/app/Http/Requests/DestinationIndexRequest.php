<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class DestinationIndexRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'category' => ['sometimes', 'in:peak,trail,camp,viewpoint,waterfall,landmark'],
            'difficulty' => ['sometimes', 'in:minor,major,technical'],
            'cursor' => ['sometimes', 'string'],
            'bounds' => ['sometimes'],
        ];
    }
}
