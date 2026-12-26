<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class SyncOnboardingRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'categories' => ['sometimes', 'array'],
            'categories.*' => ['in:peak,trail,camp,viewpoint,waterfall,landmark'],
            'difficulties' => ['sometimes', 'array'],
            'difficulties.*' => ['in:minor,major,technical'],
            'home_region' => ['nullable', 'in:NCR,CAR,Region I,Region II,Region III,Region IV-A,MIMAROPA,Region V,Region VI,NIR,Region VII,Region VIII,Region IX,Region X,Region XI,Region XII,Region XIII,BARMM'],
        ];
    }
}
