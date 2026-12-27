<?php

namespace App\Http\Resources;

use App\Support\PublicAccessStatus;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class DestinationListResource extends JsonResource
{
    public static $wrap = null;

    public function toArray(Request $request): array
    {
        $trail = $this->mainTrail;

        return [
            'id' => $this->id,
            'name' => $this->name,
            'slug' => $this->slug,
            'category' => $this->category,
            'difficulty' => $this->difficulty,
            'region' => $this->region,
            'elevation_m' => $this->elevation_m,
            'latitude' => $this->latitude !== null ? (float) $this->latitude : null,
            'longitude' => $this->longitude !== null ? (float) $this->longitude : null,
            'access_status' => PublicAccessStatus::from($trail?->access_status, $trail?->access_status_checked_at),
            'access_status_checked_at' => $trail?->access_status_checked_at,
        ];
    }
}
