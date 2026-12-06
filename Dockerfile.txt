FROM tomcat:9-jdk17
RUN rm -rf /usr/local/tomcat/webapps/*
COPY . /usr/local/tomcat/webapps/SistemaZolanOline/
EXPOSE 8080
CMD ["catalina.sh", "run"]
