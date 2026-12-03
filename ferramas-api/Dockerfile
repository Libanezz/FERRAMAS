FROM eclipse-temurin:17-jdk AS build
WORKDIR /app

COPY .mvn/ .mvn/
COPY mvnw pom.xml ./
RUN chmod +x mvnw && ./mvnw dependency:go-offline -B

COPY src ./src
RUN ./mvnw package -DskipTests -B

FROM eclipse-temurin:17-jre
WORKDIR /app

COPY --from=build /app/target/ferramas-api-0.0.1-SNAPSHOT.jar app.jar

# Límite de memoria adecuado para el plan Free de Render (512 MB RAM)
ENV JAVA_TOOL_OPTIONS="-Xmx350m -Xms128m"
EXPOSE 8090

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
