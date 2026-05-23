# Dockerized Spring Boot Demo

A minimal Spring Boot 4 app that is set up to be containerized the right way.

This project is a good starting point for learning:
- multi-stage Docker builds
- fast/reproducible Maven builds with dependency caching
- layered Spring Boot jars for better Docker layer reuse
- secure runtime images (distroless + non-root user)

## Tech Stack

- Java 21
- Spring Boot `4.1.0-SNAPSHOT`
- Maven Wrapper (`mvnw`, `mvnw.cmd`)
- Docker (BuildKit features enabled in Dockerfile syntax)

## Project Structure

```text
.
|-- Dockerfile
|-- pom.xml
|-- src
|   |-- main
|   |   |-- java/com/docker/demo/DemoApplication.java
|   |   `-- resources/application.yaml
|   `-- test
|       `-- java/com/docker/demo/DemoApplicationTests.java
`-- .dockerignore
```

## Prerequisites

- JDK 21 (for local Maven runs)
- Docker Desktop / Docker Engine

## Run Locally (Without Docker)

### Windows (PowerShell/CMD)

```powershell
.\mvnw.cmd spring-boot:run
```

### macOS/Linux

```bash
./mvnw spring-boot:run
```

App starts on `http://localhost:8080`.

## Build and Test Locally

### Windows

```powershell
.\mvnw.cmd clean test
.\mvnw.cmd clean package -DskipTests
```

### macOS/Linux

```bash
./mvnw clean test
./mvnw clean package -DskipTests
```

## Run with Docker

Build the image:

```bash
docker build -t demo:local .
```

Run the container:

```bash
docker run --rm -p 8080:8080 --name demo-local demo:local
```

## Why This Dockerfile Is Production-Friendly

- Uses a **multi-stage build** so build tools are excluded from the runtime image.
- Uses Maven cache mounts (`--mount=type=cache,target=/root/.m2`) for faster rebuilds.
- Extracts Spring Boot layers to improve Docker cache efficiency on code changes.
- Runs on a **distroless Java 21 image** as a **non-root** user to reduce attack surface.
- Sets `-XX:MaxRAMPercentage=75.0` to make JVM memory usage container-aware.

## Notes

- Current app is a minimal starter with no custom API endpoints yet.
- Spring application name is set to `demo` in `application.yaml`.

## Next Steps

If you want to evolve this into a real service, add:
- a sample REST controller
- Spring Boot Actuator for health checks
- a `docker-compose.yml` for local multi-service development
