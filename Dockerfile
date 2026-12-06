FROM tomcat:9-jdk17
RUN apt-get update && apt-get install -y ant && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY . .
RUN ant -v clean dist > build.log 2>&1; cat build.log; echo "---FIM---"; cat build.log | tail -100
RUN rm -rf /usr/local/tomcat/webapps/*
RUN cp dist/*.war /usr/local/tomcat/webapps/ROOT.war
EXPOSE 8080
CMD ["catalina.sh", "run"]
