# syntax=docker/dockerfile:1.7

FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /workspace

# Copy dependency descriptors first to maximize Docker layer cache hits.
COPY pom.xml ./
RUN --mount=type=cache,target=/root/.m2 mvn -B -ntp -DskipTests dependency:go-offline

# Copy source code and build executable jar.
COPY src ./src
RUN --mount=type=cache,target=/root/.m2 mvn -B -ntp -DskipTests clean package

# Extract Spring Boot layers for better image layer reuse.
RUN set -eux; \
    java -Djarmode=tools -jar target/*.jar extract --layers --destination extracted; \
    mv extracted/application/*.jar extracted/application/app.jar

FROM gcr.io/distroless/java21-debian12:nonroot AS runtime
WORKDIR /app

COPY --from=build /workspace/extracted/dependencies/ ./
COPY --from=build /workspace/extracted/snapshot-dependencies/ ./
COPY --from=build /workspace/extracted/application/ ./

EXPOSE 8080

ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75.0", "-Dfile.encoding=UTF-8", "-jar", "app.jar"]
#docker build -t demo:local .
#docker run --rm -p 8080:8080 --name demo-local demo:local