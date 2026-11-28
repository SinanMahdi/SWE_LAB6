<?php

declare(strict_types=1);

namespace HealthFinder\Database;

/**
 * Splits a .sql file into single statements so each one can be run (and
 * fail) on its own. Semicolons inside quoted strings are not separators.
 */
final class SqlSplitter
{
    /** @return list<string> */
    public static function split(string $sql): array
    {
        $statements = [];
        $current = '';
        $quote = null;
        $length = strlen($sql);

        for ($i = 0; $i < $length; $i++) {
            $ch = $sql[$i];

            if ($quote !== null) {
                $current .= $ch;
                if ($ch === '\\' && $i + 1 < $length) {
                    $current .= $sql[++$i];
                } elseif ($ch === $quote) {
                    if ($i + 1 < $length && $sql[$i + 1] === $quote) {
                        $current .= $sql[++$i];   // doubled quote: '' inside '...'
                    } else {
                        $quote = null;
                    }
                }
                continue;
            }

            if ($ch === '-' && substr($sql, $i, 2) === '--') {
                $end = strpos($sql, "\n", $i);
                $i = $end === false ? $length : $end;
                $current .= "\n";
                continue;
            }
            if ($ch === "'" || $ch === '"') {
                $quote = $ch;
            }
            if ($ch === ';') {
                $statements[] = trim($current);
                $current = '';
                continue;
            }
            $current .= $ch;
        }
        $statements[] = trim($current);

        return array_values(array_filter($statements, fn (string $s) => $s !== ''));
    }
}
