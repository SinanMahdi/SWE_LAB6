<?php

declare(strict_types=1);

namespace HealthFinder\Auth;

interface UserRepository
{
    public function findByPhone(string $phone): ?User;

    public function findById(int $id): ?User;

    public function create(string $name, string $phone, string $passwordHash): User;
}
