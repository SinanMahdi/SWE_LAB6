<?php

declare(strict_types=1);

namespace HealthFinder\Directory;

interface DoctorRepository
{
    public function search(SearchCriteria $criteria): Page;

    public function find(string $id): ?Doctor;
}
