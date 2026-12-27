<?php

use App\Http\Middleware\AssignRequestId;
use App\Support\ApiError;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\HttpExceptionInterface;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
        apiPrefix: 'api/v1',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        $middleware->append(AssignRequestId::class);
        $middleware->redirectGuestsTo(fn () => null);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->shouldRenderJsonWhen(
            fn (Request $request) => $request->is('api/*') || $request->expectsJson(),
        );

        $exceptions->context(function (): array {
            $requestId = request()->attributes->get('request_id');

            return is_string($requestId) && $requestId !== ''
                ? ['request_id' => $requestId]
                : [];
        });

        $exceptions->render(function (\Throwable $e, Request $request) {
            if (! $request->is('api/*')) {
                return null;
            }

            $status = 500;
            $message = 'Server error';
            $errors = null;

            if ($e instanceof AuthenticationException) {
                $status = 401;
                $authMessage = $e->getMessage();
                $message = ($authMessage === '' || $authMessage === 'Unauthenticated.' || $authMessage === 'Unauthenticated')
                    ? 'Unauthenticated'
                    : $authMessage;
            } elseif ($e instanceof AuthorizationException) {
                $status = $e->status() ?? 403;
                $message = 'Forbidden';
            } elseif ($e instanceof ValidationException) {
                $status = 422;
                $errors = $e->errors();
                $flat = collect($errors)->flatten();
                $message = $flat->contains('Could not create the account.')
                    ? 'Could not create the account.'
                    : ($flat->contains('Could not reset the password.')
                        ? 'Could not reset the password.'
                        : 'Validation failed');
            } elseif ($e instanceof HttpExceptionInterface) {
                $status = $e->getStatusCode();
                $message = $e->getMessage() !== '' ? $e->getMessage() : 'Request failed';
            }

            $code = match ($status) {
                401 => 'unauthenticated',
                403 => 'forbidden',
                404 => 'not_found',
                422 => 'validation',
                429 => 'rate_limited',
                default => 'server_error',
            };

            $requestId = $request->attributes->get('request_id');
            if (! is_string($requestId) || $requestId === '') {
                $incoming = $request->headers->get('X-Request-Id');
                $requestId = is_string($incoming) && $incoming !== ''
                    ? $incoming
                    : (string) Str::uuid();
            }

            $response = ApiError::json($code, $message, $status, $requestId, $errors);
            $response->headers->set('X-Request-Id', $requestId);

            return $response;
        });
    })->create();
