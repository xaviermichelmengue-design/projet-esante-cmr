FROM alpine:latest

# Installation de Java JRE sur Alpine (léger)
RUN apk add --no-cache openjdk17-jre

WORKDIR /app

COPY target/*.jar app.jar

EXPOSE 8082

ENTRYPOINT ["java", "-jar", "app.jar"]
