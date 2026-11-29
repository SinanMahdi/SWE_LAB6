<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Unit\Auth;

use HealthFinder\Auth\AuthService;
use HealthFinder\Auth\TokenRepository;
use HealthFinder\Auth\User;
use HealthFinder\Auth\UserRepository;
use HealthFinder\Http\HttpException;
use HealthFinder\Shared\BusinessRuleException;
use HealthFinder\Shared\ValidationException;
use HealthFinder\Tests\Support\FixedClock;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\MockObject\MockObject;
use PHPUnit\Framework\TestCase;

final class AuthServiceTest extends TestCase
{
    private UserRepository&MockObject $users;
    private TokenRepository&MockObject $tokens;
    private FixedClock $clock;
    private AuthService $auth;

    protected function setUp(): void
    {
        $this->users = $this->createMock(UserRepository::class);
        $this->tokens = $this->createMock(TokenRepository::class);
        $this->clock = new FixedClock('2026-12-01 10:00:00');
        $this->auth = new AuthService($this->users, $this->tokens, $this->clock, fn () => 'fixed-token');
    }

    public function testRegisterStoresHashedPasswordAndReturnsToken(): void
    {
        $this->users->method('findByPhone')->willReturn(null);
        $this->users->expects(self::once())->method('create')
            ->with('Sinan Mahdi', '01712345678', self::callback(
                fn (string $hash) => $hash !== 'secret123' && password_verify('secret123', $hash)
            ))
            ->willReturn(new User(7, 'Sinan Mahdi', '01712345678', 'hash'));
        $this->tokens->expects(self::once())->method('store')
            ->with(hash('sha256', 'fixed-token'), 7, self::callback(
                fn ($expires) => $expires->format('Y-m-d') === '2026-12-08'
            ));

        $session = $this->auth->register(['name' => ' Sinan Mahdi ', 'phone' => '01712345678', 'password' => 'secret123']);

        self::assertSame('fixed-token', $session['token']);
        self::assertSame(7, $session['user']->id);
    }

    /** @return iterable<string, array{array<string, string>, string}> */
    public static function invalidRegistrations(): iterable
    {
        yield 'short name' => [['name' => 'A', 'phone' => '01712345678', 'password' => 'secret123'], 'name'];
        yield 'phone with 10 digits' => [['name' => 'Rafi', 'phone' => '0171234567', 'password' => 'secret123'], 'phone'];
        yield 'phone not 01[3-9]' => [['name' => 'Rafi', 'phone' => '01212345678', 'password' => 'secret123'], 'phone'];
        yield 'password too short' => [['name' => 'Rafi', 'phone' => '01712345678', 'password' => 'abc12'], 'password'];
        yield 'password without digit' => [['name' => 'Rafi', 'phone' => '01712345678', 'password' => 'abcdefgh'], 'password'];
        // bcrypt silently ignores bytes after 72, so longer passwords are refused (contract: maxLength 72)
        yield 'password over 72 bytes' => [['name' => 'Rafi', 'phone' => '01712345678', 'password' => str_repeat('a1', 37)], 'password'];
        // Schemathesis in CI: 7 characters but 9 UTF-8 bytes passed strlen() >= 8; the contract counts characters
        yield 'password of 7 characters in 9 bytes' => [['name' => 'Rafi', 'phone' => '01712345678', 'password' => "0A\u{e6}b\u{e8}c1"], 'password'];
    }

    /** @param array<string, string> $input */
    #[DataProvider('invalidRegistrations')]
    public function testRegisterValidatesEachField(array $input, string $field): void
    {
        $this->users->expects(self::never())->method('create');

        try {
            $this->auth->register($input);
            self::fail('Expected ValidationException');
        } catch (ValidationException $e) {
            self::assertArrayHasKey($field, $e->errors());
        }
    }

    public function testRegisterRejectsPhoneThatIsAlreadyUsed(): void
    {
        $this->users->method('findByPhone')->willReturn(new User(1, 'Old', '01712345678', 'h'));

        $this->expectException(BusinessRuleException::class);
        $this->auth->register(['name' => 'Rafi', 'phone' => '01712345678', 'password' => 'secret123']);
    }

    public function testLoginWithCorrectPasswordIssuesToken(): void
    {
        $this->users->method('findByPhone')->with('01712345678')
            ->willReturn(new User(7, 'Sinan', '01712345678', password_hash('secret123', PASSWORD_DEFAULT)));
        $this->tokens->expects(self::once())->method('store');

        $session = $this->auth->login(['phone' => '01712345678', 'password' => 'secret123']);

        self::assertSame('fixed-token', $session['token']);
    }

    public function testLoginWithWrongPasswordGives401WithoutSayingWhichPartWasWrong(): void
    {
        $this->users->method('findByPhone')
            ->willReturn(new User(7, 'Sinan', '01712345678', password_hash('secret123', PASSWORD_DEFAULT)));
        $this->tokens->expects(self::never())->method('store');

        try {
            $this->auth->login(['phone' => '01712345678', 'password' => 'wrong-pass1']);
            self::fail('Expected 401');
        } catch (HttpException $e) {
            self::assertSame(401, $e->getCode());
            self::assertSame('Wrong phone number or password.', $e->getMessage());
        }
    }

    public function testLoginWithUnknownPhoneGivesTheSame401(): void
    {
        $this->users->method('findByPhone')->willReturn(null);

        $this->expectExceptionMessage('Wrong phone number or password.');
        $this->auth->login(['phone' => '01799999999', 'password' => 'secret123']);
    }

    public function testTokenIsLookedUpByItsHashAndCurrentTime(): void
    {
        $this->tokens->expects(self::once())->method('userIdFor')
            ->with(hash('sha256', 'abc'), $this->clock->now())
            ->willReturn(7);

        self::assertSame(7, $this->auth->userIdForToken('abc'));
    }

    public function testLogoutDeletesTheToken(): void
    {
        $this->tokens->expects(self::once())->method('delete')->with(hash('sha256', 'abc'));

        $this->auth->logout('abc');
    }
}
