<?php

declare(strict_types=1);

namespace HealthFinder\Directory;

use HealthFinder\Http\Request;
use HealthFinder\Http\Response;
use HealthFinder\Http\Router;
use HealthFinder\Shared\NotFoundException;

final class DirectoryController
{
    public function __construct(
        private readonly DoctorRepository $doctors,
        private readonly HospitalRepository $hospitals,
    ) {
    }

    public function register(Router $router): void
    {
        $router->get('/api/doctors', $this->listDoctors(...));
        $router->get('/api/doctors/{id}', $this->showDoctor(...));
        $router->get('/api/hospitals', $this->listHospitals(...));
        $router->get('/api/hospitals/{id}', $this->showHospital(...));
    }

    public function listDoctors(Request $request): Response
    {
        return $this->pageResponse($this->doctors->search(SearchCriteria::fromQuery($request->query)));
    }

    public function showDoctor(Request $request): Response
    {
        $doctor = $this->doctors->find((string) $request->attribute('id'))
            ?? throw new NotFoundException('Doctor not found.');

        return Response::json(['data' => $doctor->toArray()]);
    }

    public function listHospitals(Request $request): Response
    {
        return $this->pageResponse($this->hospitals->search(SearchCriteria::fromQuery($request->query)));
    }

    public function showHospital(Request $request): Response
    {
        $hospital = $this->hospitals->find((string) $request->attribute('id'))
            ?? throw new NotFoundException('Hospital not found.');

        return Response::json(['data' => $hospital->toArray()]);
    }

    private function pageResponse(Page $page): Response
    {
        return Response::json([
            'data' => array_map(fn (Doctor|Hospital $item) => $item->toArray(), $page->items),
            'meta' => ['page' => $page->page, 'perPage' => $page->perPage, 'total' => $page->total],
        ]);
    }
}
