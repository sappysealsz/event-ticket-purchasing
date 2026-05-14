<?php

declare(strict_types=1);

namespace App\Services;

use App\Database\Connection;
use App\Helpers\JwtHelper;
use App\Repositories\UserRepository;

class AuthService
{
    private UserRepository $userRepo;
    private string         $jwtSecret;

    public function __construct()
    {
        $this->userRepo  = new UserRepository();
        $env             = Connection::loadEnv();
        $this->jwtSecret = $env['JWT_SECRET'] ?? 'change_this_secret';
    }

    public function register(string $name, string $email, string $password): array
    {
        $name     = trim($name);
        $email    = trim($email);

        if ($name === '' || $email === '' || $password === '') {
            return ['error' => true, 'code' => 422, 'message' => 'Name, email and password are required'];
        }
        if (strlen($name) < 2) {
            return ['error' => true, 'code' => 422, 'message' => 'Name must be at least 2 characters'];
        }
        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            return ['error' => true, 'code' => 422, 'message' => 'Invalid email format'];
        }
        if (strlen($password) < 8) {
            return ['error' => true, 'code' => 422, 'message' => 'Password must be at least 8 characters'];
        }
        if ($this->userRepo->findByEmail($email) !== null) {
            return ['error' => true, 'code' => 409, 'message' => 'Email already in use'];
        }

        $hash  = password_hash($password, PASSWORD_BCRYPT);
        $id    = $this->userRepo->create($name, $email, $hash);
        $token = $this->issueToken($id);

        return ['id' => $id, 'name' => $name, 'email' => $email, 'token' => $token];
    }

    public function login(string $email, string $password): array
    {
        $email = trim($email);

        if ($email === '' || $password === '') {
            return ['error' => true, 'code' => 422, 'message' => 'Email and password are required'];
        }

        $user = $this->userRepo->findByEmail($email);
        if ($user === null || !password_verify($password, $user['password_hash'])) {
            return ['error' => true, 'code' => 401, 'message' => 'Invalid credentials'];
        }

        $token = $this->issueToken((int) $user['id']);
        return [
            'id'    => (int) $user['id'],
            'name'  => $user['name'],
            'email' => $user['email'],
            'token' => $token,
        ];
    }

    private function issueToken(int $userId): string
    {
        return JwtHelper::encode([
            'sub' => $userId,
            'iat' => time(),
            'exp' => time() + 86400, // 24 hours
        ], $this->jwtSecret);
    }
}
