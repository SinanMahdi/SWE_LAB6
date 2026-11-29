<?php

declare(strict_types=1);

namespace HealthFinder\Tests\Integration;

use HealthFinder\Bootstrap\App;
use HealthFinder\Http\Kernel;
use HealthFinder\Http\Request;
use HealthFinder\Http\Response;

/**
 * HTTP-level integration test: real composition root, controllers,
 * services and MySQL, driven through the Kernel without a web server.
 * Unit tests mock the repositories; this test proves the wiring.
 */
final class ApiFlowTest extends DatabaseTestCase
{
    private Kernel $api;

    protected function setUp(): void
    {
        parent::setUp();
        $this->api = App::create(['cors_origin' => '*', 'storage_dir' => sys_get_temp_dir() . '/hf-test'], self::$pdo);
    }

    public function testPatientJourneyFromRegistrationToPaidSerial(): void
    {
        self::assertSame('up', $this->call('GET', '/api/health')->body['database']);

        $session = $this->call('POST', '/api/auth/register', body: [
            'name' => 'Flow Patient', 'phone' => '01780000001', 'password' => 'flowpass1',
        ]);
        self::assertSame(201, $session->status);
        $token = $session->body['data']['token'];
        self::assertSame('Flow Patient', $this->call('GET', '/api/auth/me', token: $token)->body['data']['name']);

        $doctors = $this->call('GET', '/api/doctors', ['division' => 'barisal', 'district' => 'barguna']);
        self::assertContains('B001', array_column($doctors->body['data'], 'id'));

        $days = $this->call('GET', '/api/doctors/B001/availability')->body['data'];
        self::assertNotEmpty($days);
        $date = end($days)['date'];

        $booked = $this->call('POST', '/api/appointments', body: ['doctorId' => 'B001', 'date' => $date], token: $token);
        self::assertSame(201, $booked->status);
        $id = $booked->body['data']['id'];
        self::assertSame(1, $booked->body['data']['serial']);

        $again = $this->call('POST', '/api/appointments', body: ['doctorId' => 'B001', 'date' => $date], token: $token);
        self::assertSame('ALREADY_BOOKED', $again->body['error']['code']);

        $fee = $this->call('GET', "/api/appointments/{$id}/fee", token: $token);
        self::assertSame(['policy' => 'standard', 'amountPoisha' => 50000], $fee->body['data']);

        $paid = $this->call('POST', "/api/appointments/{$id}/pay", body: ['method' => 'bkash', 'wallet' => '01712345678'], token: $token);
        self::assertSame(201, $paid->status);
        self::assertSame('paid', $paid->body['data']['status']);

        $mine = $this->call('GET', '/api/appointments', token: $token)->body['data'];
        self::assertSame('confirmed', $mine[0]['status']);

        $inbox = $this->call('GET', '/api/notifications', token: $token)->body['data'];
        self::assertSame(['Payment received', 'Serial 1 booked'], array_column($inbox, 'title'));
        self::assertSame(204, $this->call('POST', "/api/notifications/{$inbox[0]['id']}/read", token: $token)->status);

        $cancelled = $this->call('POST', "/api/appointments/{$id}/cancel", token: $token);
        self::assertSame('cancelled', $cancelled->body['data']['status']);

        self::assertSame(204, $this->call('POST', '/api/auth/logout', token: $token)->status);
        self::assertSame(401, $this->call('GET', '/api/auth/me', token: $token)->status);
    }

    public function testOtherPatientsCannotSeeOrPayMySerial(): void
    {
        $owner = $this->register('01780000002');
        $stranger = $this->register('01780000003');
        $days = $this->call('GET', '/api/doctors/B001/availability')->body['data'];
        $id = $this->call('POST', '/api/appointments', body: ['doctorId' => 'B001', 'date' => end($days)['date']], token: $owner)
            ->body['data']['id'];

        self::assertSame(404, $this->call('GET', "/api/appointments/{$id}/fee", token: $stranger)->status);
        self::assertSame(404, $this->call('POST', "/api/appointments/{$id}/pay", body: ['method' => 'cash'], token: $stranger)->status);
        self::assertSame(404, $this->call('POST', "/api/appointments/{$id}/cancel", token: $stranger)->status);
        self::assertSame([], $this->call('GET', '/api/appointments', token: $stranger)->body['data']);
    }

    public function testHospitalEndpointsAndUnknownIds(): void
    {
        self::assertSame('H001', $this->call('GET', '/api/hospitals/H001')->body['data']['id']);
        self::assertSame(404, $this->call('GET', '/api/hospitals/NOPE')->status);
        self::assertSame(404, $this->call('GET', '/api/doctors/NOPE/availability')->status);
        self::assertSame(64, $this->call('GET', '/api/hospitals', ['perPage' => '50'])->body['meta']['total']);
    }

    private function register(string $phone): string
    {
        return $this->call('POST', '/api/auth/register', body: [
            'name' => 'Patient ' . $phone, 'phone' => $phone, 'password' => 'secret123',
        ])->body['data']['token'];
    }

    /**
     * @param array<string, string> $query
     * @param array<string, mixed>  $body
     */
    private function call(string $method, string $path, array $query = [], array $body = [], ?string $token = null): Response
    {
        $headers = $token === null ? [] : ['authorization' => 'Bearer ' . $token];

        return $this->api->handle(new Request($method, $path, $query, $body, $headers));
    }
}
