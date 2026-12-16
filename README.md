
# Petclinic Operations

Repozytorium operacyjne projektu Spring Petclinic.

Pipeline Jenkins automatycznie pobiera aplikację,
uruchamia testy, buduje obraz Docker i wdraża kontenery.

## Jenkins

- Job name: Petclinic-Docker
- Git branch: docker

## Application

- Direct URL: http://localhost:8090/
- Proxy URL: http://localhost:8091/

## Docker

- Application container: burger-petclinic
- Proxy container: burger-proxy
- Docker network: burger-net
- Application internal port: 8080
- Nginx internal port: 80
- Direct host port: 8090
- Proxy host port: 8091

## Request flow through Nginx

Browser
  -> localhost:8091
  -> Nginx (burger-proxy)
  -> burger-petclinic:8080
  -> Spring Petclinic

Nginx forwards requests to the application
using the Docker network burger-net.

## Pipeline stages

1. Operations
2. Application
3. Environment
4. Build
5. Image
6. Network
7. Run
8. After Run
9. Connection
10. Proxy
