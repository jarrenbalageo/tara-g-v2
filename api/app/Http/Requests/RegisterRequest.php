<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class RegisterRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'display_name' => ['required', 'string', 'min:1', 'max:80'],
            'email' => ['required', 'email'],
            'password' => ['required', 'string', 'min:8', 'confirmed'],
            'location_evidence_consent' => ['accepted'],
            'terms_accepted' => ['accepted'],
            'terms_version' => ['required', 'in:2026-12-26'],
            'onboarding' => ['sometimes', 'array'],
            'onboarding.categories' => ['sometimes', 'array'],
            'onboarding.categories.*' => ['in:peak,trail,camp,viewpoint,waterfall,landmark'],
            'onboarding.difficulties' => ['sometimes', 'array'],
            'onboarding.difficulties.*' => ['in:minor,major,technical'],
            'onboarding.home_region' => ['nullable', 'in:NCR,CAR,Region I,Region II,Region III,Region IV-A,MIMAROPA,Region V,Region VI,NIR,Region VII,Region VIII,Region IX,Region X,Region XI,Region XII,Region XIII,BARMM'],
        ];
    }
}
