<?php

declare(strict_types=1);

namespace HealthFinder\Auth;

use Closure;
use HealthFinder\Http\Authenticator;
use HealthFinder\Http\HttpException;
use HealthFinder\Shared\BusinessRuleException;
use HealthFinder\Shared\Clock;
use HealthFinder\Shared\Input;
use HealthFinder\Shared\ValidationException;

/**
 * Patient accounts: register, log in, resolve and revoke bearer tokens.
 * Tokens are random 256-bit strings; only their SHA-256 hash is stored.
 */
final class AuthService implements Authenticator
{
    public const TOKEN_DAYS = 7;
    private const BAD_LOGIN = 'Wrong phone number or password.';

    /** @var Closure(): string */
    private readonly Closure $newToken;

    public function __construct(
        private readonly UserRepository $users,
        private readonly TokenRepository $tokens,
        private readonly Clock $clock,
        ?Closure $tokenGenerator = null,
    ) {
        $this->newToken = $tokenGenerator ?? static fn (): string => bin2hex(random_bytes(32));
    }

    /**
     * @param array<string, mixed> $input name, phone, password
     * @return array{user: User, token: string}
     */
    public function register(array $input): array
    {
        $name = Input::string($input, 'name');
        $phone = Input::string($input, 'phone');
        $password = Input::string($input, 'password', trim: false);

        $errors = [];
        if (mb_strlen($name) < 2 || mb_strlen($name) > 80) {
            $errors['name'] = 'Name must be 2 to 80 characters.';
        }
        if (!self::isBangladeshMobile($phone)) {
            $errors['phone'] = 'Enter an 11-digit mobile number like 01712345678.';
        }
        // minimum in characters (as the contract says), maximum in bytes (bcrypt reads 72 bytes)
        if (mb_strlen($password) < 8 || strlen($password) > 72 || !preg_match('/[A-Za-z]/', $password) || !preg_match('/\d/', $password)) {
            $errors['password'] = 'Password needs 8 to 72 characters with letters and digits.';
        }
        if ($errors !== []) {
            throw new ValidationException($errors);
        }
        if ($this->users->findByPhone($phone) !== null) {
            throw new BusinessRuleException('PHONE_TAKEN', 'An account with this phone number already exists.');
        }

        $user = $this->users->create($name, $phone, password_hash($password, PASSWORD_DEFAULT));

        return ['user' => $user, 'token' => $this->issueToken($user->id)];
    }

    /**
     * @param array<string, mixed> $input phone, password
     * @return array{user: User, token: string}
     */
    public function login(array $input): array
    {
        $phone = Input::string($input, 'phone');
        $password = Input::string($input, 'password', trim: false);

        $user = $phone === '' ? null : $this->users->findByPhone($phone);
        if ($user === null || !password_verify($password, $user->passwordHash)) {
            throw HttpException::unauthorized(self::BAD_LOGIN);
        }

        return ['user' => $user, 'token' => $this->issueToken($user->id)];
    }

    public function userIdForToken(string $token): ?int
    {
        return $this->tokens->userIdFor(hash('sha256', $token), $this->clock->now());
    }

    public function logout(string $token): void
    {
        $this->tokens->delete(hash('sha256', $token));
    }

    public function user(int $id): ?User
    {
        return $this->users->findById($id);
    }

    public static function isBangladeshMobile(string $phone): bool
    {
        return (bool) preg_match('/^01[3-9]\d{8}$/', $phone);
    }

    private function issueToken(int $userId): string
    {
        $token = ($this->newToken)();
        $this->tokens->store(
            hash('sha256', $token),
            $userId,
            $this->clock->now()->modify('+' . self::TOKEN_DAYS . ' days'),
        );

        return $token;
    }
}
