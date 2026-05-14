<?php

declare(strict_types=1);

namespace App\Database;

use PDO;
use PDOException;

class Connection
{
    private static ?PDO $instance = null;

    public static function getInstance(): PDO
    {
        if (self::$instance === null) {
            $env = self::loadEnv();
            $dsn = sprintf(
                'mysql:host=%s;port=%s;dbname=%s;charset=utf8mb4',
                $env['DB_HOST'],
                $env['DB_PORT'] ?? '3306',
                $env['DB_NAME']
            );
            try {
                self::$instance = new PDO($dsn, $env['DB_USER'], $env['DB_PASS'], [
                    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
                    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                    PDO::ATTR_EMULATE_PREPARES   => false,
                ]);
            } catch (PDOException $e) {
                http_response_code(500);
                echo json_encode(['success' => false, 'data' => null, 'message' => 'Database connection failed']);
                exit;
            }
        }
        return self::$instance;
    }

    public static function loadEnv(): array
    {
        $envFile = dirname(__DIR__, 2) . '/.env';
        if (!file_exists($envFile)) {
            // Fall back to environment variables (e.g. Docker)
            return [
                'DB_HOST' => getenv('DB_HOST') ?: 'localhost',
                'DB_PORT' => getenv('DB_PORT') ?: '3306',
                'DB_NAME' => getenv('DB_NAME') ?: 'eventeny',
                'DB_USER' => getenv('DB_USER') ?: 'root',
                'DB_PASS' => getenv('DB_PASS') ?: '',
                'JWT_SECRET' => getenv('JWT_SECRET') ?: 'change_this_secret',
            ];
        }

        $lines = file($envFile, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
        $env = [];
        foreach ($lines as $line) {
            if (str_starts_with(trim($line), '#') || !str_contains($line, '=')) {
                continue;
            }
            [$key, $value] = explode('=', $line, 2);
            $env[trim($key)] = trim($value);
        }
        return $env;
    }

    private function __construct() {}
    private function __clone() {}
}
