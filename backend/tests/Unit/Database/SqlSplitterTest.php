<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Unit\Database;

use HealthFinder\Database\SqlSplitter;
use PHPUnit\Framework\TestCase;

final class SqlSplitterTest extends TestCase
{
    public function testSplitsStatementsOnSemicolons(): void
    {
        $sql = "CREATE TABLE a (id INT);\nCREATE TABLE b (id INT);\n";

        self::assertSame(['CREATE TABLE a (id INT)', 'CREATE TABLE b (id INT)'], SqlSplitter::split($sql));
    }

    public function testKeepsSemicolonsInsideQuotedStrings(): void
    {
        $sql = "INSERT INTO t VALUES ('Sat; Sun', \"x;y\");\nSELECT 1;";

        self::assertSame(["INSERT INTO t VALUES ('Sat; Sun', \"x;y\")", 'SELECT 1'], SqlSplitter::split($sql));
    }

    public function testHandlesEscapedQuotes(): void
    {
        $sql = "INSERT INTO t VALUES ('Cox\\'s Bazar; Sadar'), ('It''s');";

        self::assertSame(["INSERT INTO t VALUES ('Cox\\'s Bazar; Sadar'), ('It''s')"], SqlSplitter::split($sql));
    }

    public function testDropsLineCommentsAndBlankStatements(): void
    {
        $sql = "-- create the table; really\nCREATE TABLE a (id INT);\n\n;\n-- end";

        self::assertSame(['CREATE TABLE a (id INT)'], SqlSplitter::split($sql));
    }
}
