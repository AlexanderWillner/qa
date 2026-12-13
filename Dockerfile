# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT

# Software quality demo: static vs dynamic testing.
# Build the image, run the tests and show the demo - everything on JDK 25.
FROM eclipse-temurin:25-jdk AS build
# Python renders the dependency license inventory in the report image.
# hadolint ignore=DL3008
RUN apt-get update && apt-get install -y --no-install-recommends python3 \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./
COPY tools/ tools/
RUN ./mvnw -B -q dependency:go-offline
COPY src/ src/
RUN ./mvnw -B verify

# Slim runtime: only the compiled demo, no build tools.
FROM eclipse-temurin:25-jre
WORKDIR /app
COPY --from=build /app/target/classes/ ./classes/
USER 10001:10001
CMD ["java", "-cp", "classes", "ws.willner.quality.AverageDemo"]
