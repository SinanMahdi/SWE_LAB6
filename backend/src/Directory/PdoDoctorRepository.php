<?php

declare(strict_types=1);

namespace HealthFinder\Directory;

use HealthFinder\Database\Database;
use PDO;

final class PdoDoctorRepository implements DoctorRepository
{
    private readonly PDO $pdo;

    public function __construct(?PDO $pdo = null)
    {
        $this->pdo = $pdo ?? Database::getInstance()->connection();
    }

    public function search(SearchCriteria $criteria): Page
    {
        [$where, $params] = LocationFilter::build($criteria, withSpeciality: true);

        $count = $this->pdo->prepare("SELECT COUNT(*) FROM doctors {$where}");
        $count->execute($params);

        $stmt = $this->pdo->prepare("SELECT * FROM doctors {$where} ORDER BY name, id LIMIT :limit OFFSET :offset");
        foreach ($params as $key => $value) {
            $stmt->bindValue($key, $value);
        }
        $stmt->bindValue(':limit', $criteria->perPage, PDO::PARAM_INT);
        $stmt->bindValue(':offset', $criteria->offset(), PDO::PARAM_INT);
        $stmt->execute();
        $rows = $stmt->fetchAll();

        $schedules = $this->schedulesFor(array_column($rows, 'id'));
        $items = array_map(fn (array $row) => $this->hydrate($row, $schedules[$row['id']] ?? []), $rows);

        return new Page($items, (int) $count->fetchColumn(), $criteria->page, $criteria->perPage);
    }

    public function find(string $id): ?Doctor
    {
        $stmt = $this->pdo->prepare('SELECT * FROM doctors WHERE id = ?');
        $stmt->execute([$id]);
        $row = $stmt->fetch();

        return $row === false ? null : $this->hydrate($row, $this->schedulesFor([$id])[$id] ?? []);
    }

    /**
     * @param list<string> $ids
     * @return array<string, array<int, array{0: string, 1: string}>>
     */
    private function schedulesFor(array $ids): array
    {
        if ($ids === []) {
            return [];
        }
        $marks = implode(',', array_fill(0, count($ids), '?'));
        $stmt = $this->pdo->prepare(
            "SELECT doctor_id, weekday, TIME_FORMAT(start_time, '%H:%i') AS s, TIME_FORMAT(end_time, '%H:%i') AS e
             FROM doctor_schedules WHERE doctor_id IN ({$marks}) ORDER BY weekday"
        );
        $stmt->execute($ids);
        $out = [];
        foreach ($stmt->fetchAll() as $r) {
            $out[$r['doctor_id']][(int) $r['weekday']] = [$r['s'], $r['e']];
        }

        return $out;
    }

    /**
     * @param array<string, mixed>                    $row
     * @param array<int, array{0: string, 1: string}> $schedule
     */
    private function hydrate(array $row, array $schedule): Doctor
    {
        return new Doctor(
            $row['id'], $row['name'], $row['division'], $row['district'], $row['speciality'],
            $row['contact'], $row['degrees'], $row['chamber_details'],
            (int) $row['consultation_fee'], (int) $row['daily_capacity'], $schedule,
        );
    }
}
