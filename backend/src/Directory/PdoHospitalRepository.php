<?php

declare(strict_types=1);

namespace HealthFinder\Directory;

use PDO;

final class PdoHospitalRepository implements HospitalRepository
{
    public function __construct(private readonly PDO $pdo)
    {
    }

    public function search(SearchCriteria $criteria): Page
    {
        [$where, $params] = LocationFilter::build($criteria, withSpeciality: false);

        $count = $this->pdo->prepare("SELECT COUNT(*) FROM hospitals {$where}");
        $count->execute($params);

        $stmt = $this->pdo->prepare("SELECT * FROM hospitals {$where} ORDER BY name, id LIMIT :limit OFFSET :offset");
        foreach ($params as $key => $value) {
            $stmt->bindValue($key, $value);
        }
        $stmt->bindValue(':limit', $criteria->perPage, PDO::PARAM_INT);
        $stmt->bindValue(':offset', $criteria->offset(), PDO::PARAM_INT);
        $stmt->execute();

        return new Page(
            array_map($this->hydrate(...), $stmt->fetchAll()),
            (int) $count->fetchColumn(),
            $criteria->page,
            $criteria->perPage,
        );
    }

    public function find(string $id): ?Hospital
    {
        $stmt = $this->pdo->prepare('SELECT * FROM hospitals WHERE id = ?');
        $stmt->execute([$id]);
        $row = $stmt->fetch();

        return $row === false ? null : $this->hydrate($row);
    }

    /** @param array<string, mixed> $row */
    private function hydrate(array $row): Hospital
    {
        return new Hospital(
            $row['id'], $row['name'], $row['division'], $row['district'],
            $row['address'], $row['contact'], $row['email'], $row['website'],
        );
    }
}
