FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY target/shopcalc-1.0.jar app.jar
ENV REG_NO=FA23-BSE-004
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
