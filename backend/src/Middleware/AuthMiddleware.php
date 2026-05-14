<?php

declare(strict_types=1);

namespace App\Middleware;

use App\Database\Connection;
use App\Helpers\JwtHelper;

class AuthMiddleware
{
    public static function authenticate(string $authHeader): ?int
    {
        if (!str_starts_with($authHeader, 'Bearer ')) {
            return null;
        }
        $token = substr($authHeader, 7);
        $secret = self::jwtSecret();
        $payload = JwtHelper::decode($token, $secret);
        if ($payload === null || !isset($payload['sub'])) {
            return null;
        }
        return (int) $payload['sub'];
    }

    private static function jwtSecret(): string
    {
        $env = Connection::loadEnv();
        return $env['JWT_SECRET'] ?? 'change_this_secret';
    }
}
