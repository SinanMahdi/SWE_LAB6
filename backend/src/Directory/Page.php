<?php

declare(strict_types=1);

namespace HealthFinder\Directory;

/** One page of search results plus the total number of matches. */
final class Page
{
    /** @param list<Doctor|Hospital> $items */
    public function __construct(
        public readonly array $items,
        public readonly int $total,
        public readonly int $page,
        public readonly int $perPage,
    ) {
    }
}
