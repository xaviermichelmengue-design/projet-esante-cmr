FROM alpine:latest
RUN apk add --no-cache openjdk17-jre
WORKDIR /app
COPY target/*.jar app.jar
EXPOSE 8085
ENTRYPOINT ["java", "-jar", "app.jar"]
