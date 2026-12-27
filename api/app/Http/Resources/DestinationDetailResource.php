<?php

namespace App\Http\Resources;

use App\Support\PublicAccessStatus;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class DestinationDetailResource extends JsonResource
{
    public static $wrap = null;

    public function toArray(Request $request): array
    {
        $trail = $this->mainTrail;
        $list = (new DestinationListResource($this->resource))->resolve();

        return array_merge($list, [
            'province' => $this->province,
            'municipality' => $this->municipality,
            'estimated_duration_minutes' => $this->estimated_duration_minutes,
            'jump_off_name' => $this->jump_off_name,
            'claim_radius_m' => $this->claim_radius_m,
            'trail' => $trail === null ? null : [
                'id' => $trail->id,
                'name' => $trail->name,
                'difficulty' => $trail->difficulty,
                'access_status' => PublicAccessStatus::from($trail->access_status, $trail->access_status_checked_at),
                'access_status_source_url' => $trail->access_status_source_url,
                'access_status_checked_at' => $trail->access_status_checked_at,
                'registration_required' => $trail->registration_required,
                'registration_note' => $trail->registration_note,
                'guide_required' => $trail->guide_required,
                'fees_text' => $trail->fees_text,
            ],
        ]);
    }
}
