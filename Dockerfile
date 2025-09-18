# === Stage 1: The "Build" Environment using Maven ===
# Use a base image that has the JDK and Maven installed
FROM maven:3.9-eclipse-temurin-17 AS build
# Set the working directory inside the container
WORKDIR /app
# Copy the Maven project definition file first to leverage Docker layer caching
COPY pom.xml .
# Copy the rest of your source code
COPY src ./src
# Run the Maven package command to build the .jar file, skipping tests for a faster build
RUN mvn clean package -DskipTests

# === Stage 2: The "Final" Lean Environment ===
# Use a lightweight base image with only the Java Runtime
FROM eclipse-temurin:17-jre-jammy
WORKDIR /app
# Copy ONLY the compiled .jar file from the "build" stage
# Maven places the jar file in the 'target' directory
COPY --from=build /app/target/*.jar application.jar
# The command that will run when the container starts
ENTRYPOINT ["java", "-jar", "application.jar"]