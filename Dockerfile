FROM tomcat:9-jdk17
RUN apt-get update && apt-get install -y --no-install-recommends ant && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY . .
RUN ls -la && ls -la web/WEB-INF/lib 2>&1 || ls -la WebContent/WEB-INF/lib 2>&1 || echo "sem lib"
RUN ant clean dist
RUN ls -la dist/
RUN rm -rf /usr/local/tomcat/webapps/*
RUN cp dist/*.war /usr/local/tomcat/webapps/ROOT.war
EXPOSE 8080
CMD ["catalina.sh", "run"]
