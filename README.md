# Petclinic Operations

Repozytorium operacyjne projektu Spring Petclinic.
Pipeline Jenkins buduje aplikację, tworzy obraz Docker
i uruchamia kontener.

## Jenkins

- Job name: Petclinic-Docker
- Git branch: docker

## Application

- URL: http://localhost:8090/

## Docker

- Container name: burger-petclinic
- Internal port: 8080
- Host port: 8090
- Image name: burger-petclinic:<BUILD_NUMBER>

## Pipeline stages

1. Operations
2. Application
3. Environment
4. Build
5. Image
6. Run
7. After Run
