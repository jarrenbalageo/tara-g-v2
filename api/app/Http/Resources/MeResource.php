<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class MeResource extends JsonResource
{
    public static $wrap = null;

    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'email' => $this->email,
            'display_name' => $this->profile?->display_name,
            'home_region' => $this->profile?->home_region,
            'email_verified_at' => $this->email_verified_at,
            'location_evidence_consent_at' => $this->location_evidence_consent_at,
        ];
    }
}
