<?php

declare(strict_types=1);

namespace HealthFinder\Directory;

/** Builds the shared WHERE clause for doctor and hospital searches. */
final class LocationFilter
{
    /** @return array{0: string, 1: array<string, string>} */
    public static function build(SearchCriteria $c, bool $withSpeciality): array
    {
        $where = [];
        $params = [];
        foreach (['division', 'district'] as $field) {
            if ($c->{$field} !== null) {
                $where[] = "{$field} = :{$field}";
                $params[":{$field}"] = $c->{$field};
            }
        }
        if ($withSpeciality && $c->speciality !== null) {
            $where[] = 'speciality = :speciality';
            $params[':speciality'] = $c->speciality;
        }
        if ($c->name !== null) {
            $where[] = "name LIKE :name ESCAPE '!'";
            $params[':name'] = '%' . strtr($c->name, ['!' => '!!', '%' => '!%', '_' => '!_']) . '%';
        }

        return [$where === [] ? '' : 'WHERE ' . implode(' AND ', $where), $params];
    }
}
