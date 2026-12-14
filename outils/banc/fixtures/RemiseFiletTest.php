<?php
declare(strict_types=1);

namespace App\Tests\Tarif;

use App\Tarif\Remise;
use PHPUnit\Framework\TestCase;

final class RemiseFiletTest extends TestCase
{
    public function testDixPourcentDesTroisArticles(): void
    {
        self::assertSame(1200, (new Remise())->calculer(12000, 3));
    }

    public function testAucuneRemiseSousTroisArticles(): void
    {
        self::assertSame(0, (new Remise())->calculer(12000, 2));
    }

    public function testPlafondACinquanteEuros(): void
    {
        self::assertSame(5000, (new Remise())->calculer(90000, 3));
    }
}
