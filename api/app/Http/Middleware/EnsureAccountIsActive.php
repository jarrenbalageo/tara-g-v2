<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureAccountIsActive
{
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();

        if (
            $user === null
            || $user->deleted_at !== null
            || in_array($user->status, ['suspended', 'deleted'], true)
        ) {
            throw new AuthenticationException;
        }

        return $next($request);
    }
}
