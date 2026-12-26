<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use Illuminate\Support\Facades\DB;

class HealthController extends Controller
{
    public function show()
    {
        try {
            DB::select('select 1');
            $database = 'ok';
        } catch (\Throwable $e) {
            report($e);
            $database = 'error';
        }

        try {
            DB::table('jobs')->limit(1)->get();
            $queue = 'ok';
        } catch (\Throwable $e) {
            report($e);
            $queue = 'error';
        }

        $ok = $database === 'ok' && $queue === 'ok';

        return response()->json([
            'data' => [
                'app' => 'ok',
                'database' => $database,
                'queue' => $queue,
            ],
        ], $ok ? 200 : 503);
    }
}
