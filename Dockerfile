FROM eclipse-temurin:17-jdk AS builder
RUN apt-get update && apt-get install -y ant
WORKDIR /app
COPY . .
RUN ant clean dist

FROM tomcat:10-jdk17
COPY --from=builder /app/dist/*.war /usr/local/tomcat/webapps/ROOT.war
EXPOSE 8080
CMD ["catalina.sh", "run"]
