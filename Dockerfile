
FROM eclipse-temurin:21-jre

WORKDIR /app

COPY app/target/*.jar petclinic.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "petclinic.jar"]
