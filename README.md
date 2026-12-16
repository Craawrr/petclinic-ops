
# Petclinic Operations

Repozytorium operacyjne projektu Spring Petclinic.

Pipeline Jenkins automatycznie pobiera aplikację,
uruchamia testy, buduje obrazy Docker i wdraża kontenery.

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

## Request flow

Browser
  -> localhost:8091
  -> Nginx (burger-proxy)
  -> burger-petclinic:8080
  -> Spring Petclinic

Nginx forwards requests using the Docker network burger-net.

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
11. Entry Point

## Troubleshooting - HTTP 502 Bad Gateway

### 1. Symptom

The application works directly at localhost:8090,
but returns HTTP 502 Bad Gateway through localhost:8091.

### 2. Faulty layer

The problem is in the Nginx reverse proxy configuration.
Nginx forwards requests to the wrong application port.

### 3. Evidence in logs

Docker command:

docker logs --tail 20 burger-proxy

Log message:

Connection refused

Upstream:
http://burger-petclinic:8081/

### 4. Fix

The incorrect upstream port was 8081.

The correct application port is 8080.

Correct configuration:

proxy_pass http://burger-petclinic:8080;

After correcting the configuration, the Jenkins pipeline
successfully builds and deploys the application and proxy.
The Entry Point connectivity check returns HTTP success.

## Docker containers

- burger-petclinic
- burger-proxy

Both containers use the shared Docker network burger-net.
