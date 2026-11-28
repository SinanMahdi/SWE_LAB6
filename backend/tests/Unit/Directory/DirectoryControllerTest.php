<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Unit\Directory;

use HealthFinder\Directory\DirectoryController;
use HealthFinder\Directory\Doctor;
use HealthFinder\Directory\DoctorRepository;
use HealthFinder\Directory\Hospital;
use HealthFinder\Directory\HospitalRepository;
use HealthFinder\Directory\Page;
use HealthFinder\Directory\SearchCriteria;
use HealthFinder\Http\Kernel;
use HealthFinder\Http\Request;
use HealthFinder\Http\Router;
use PHPUnit\Framework\MockObject\MockObject;
use PHPUnit\Framework\TestCase;

/**
 * The repositories are mocked, so these tests never touch MySQL.
 */
final class DirectoryControllerTest extends TestCase
{
    private DoctorRepository&MockObject $doctors;
    private HospitalRepository&MockObject $hospitals;
    private Kernel $kernel;

    protected function setUp(): void
    {
        $this->doctors = $this->createMock(DoctorRepository::class);
        $this->hospitals = $this->createMock(HospitalRepository::class);
        $router = new Router();
        (new DirectoryController($this->doctors, $this->hospitals))->register($router);
        $this->kernel = new Kernel($router);
    }

    public function testListsDoctorsWithFiltersPassedToRepository(): void
    {
        $this->doctors->expects(self::once())
            ->method('search')
            ->with(self::callback(fn (SearchCriteria $c) => $c->speciality === 'cardiologist' && $c->division === 'dhaka'))
            ->willReturn(new Page([self::doctor()], 1, 1, 20));

        $response = $this->kernel->handle(new Request('GET', '/api/doctors', ['speciality' => 'cardiologist', 'division' => 'dhaka']));

        self::assertSame(200, $response->status);
        self::assertSame('D001', $response->body['data'][0]['id']);
        self::assertSame(['page' => 1, 'perPage' => 20, 'total' => 1], $response->body['meta']);
    }

    public function testInvalidFilterNeverReachesRepository(): void
    {
        $this->doctors->expects(self::never())->method('search');

        $response = $this->kernel->handle(new Request('GET', '/api/doctors', ['speciality' => 'wizard']));

        self::assertSame(422, $response->status);
    }

    public function testShowsOneDoctorWithWeeklySchedule(): void
    {
        $this->doctors->method('find')->with('D001')->willReturn(self::doctor());

        $response = $this->kernel->handle(new Request('GET', '/api/doctors/D001'));

        self::assertSame('Dr. Test Rahman', $response->body['data']['name']);
        self::assertSame(800, $response->body['data']['consultationFee']);
        self::assertSame([['weekday' => 6, 'start' => '09:00', 'end' => '13:00']], $response->body['data']['schedule']);
    }

    public function testUnknownDoctorGives404(): void
    {
        $this->doctors->method('find')->willReturn(null);

        $response = $this->kernel->handle(new Request('GET', '/api/doctors/NOPE'));

        self::assertSame(404, $response->status);
    }

    public function testListsAndShowsHospitals(): void
    {
        $hospital = new Hospital('H001', 'Barguna General Hospital', 'barisal', 'barguna', 'Sadar Road', '043-123456', null, null);
        $this->hospitals->method('search')->willReturn(new Page([$hospital], 1, 1, 20));
        $this->hospitals->method('find')->with('H001')->willReturn($hospital);

        $list = $this->kernel->handle(new Request('GET', '/api/hospitals', ['district' => 'barguna']));
        $one = $this->kernel->handle(new Request('GET', '/api/hospitals/H001'));

        self::assertSame('Barguna General Hospital', $list->body['data'][0]['name']);
        self::assertNull($one->body['data']['email']);
    }

    private static function doctor(): Doctor
    {
        return new Doctor(
            'D001', 'Dr. Test Rahman', 'dhaka', 'dhaka', 'cardiologist', '01700000000',
            'MBBS, FCPS', "Test Clinic\nSaturday: 9 AM – 1 PM", 800, 20,
            [6 => ['09:00', '13:00']],
        );
    }
}
