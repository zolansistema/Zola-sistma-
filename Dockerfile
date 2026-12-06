FROM tomcat:9-jdk17
WORKDIR /app
COPY . .
RUN rm -rf /usr/local/tomcat/webapps/*
RUN mkdir -p /usr/local/tomcat/webapps/ROOT/WEB-INF/lib
RUN cp -r web/* /usr/local/tomcat/webapps/ROOT/ 2>/dev/null || true
RUN cp -r WebContent/* /usr/local/tomcat/webapps/ROOT/ 2>/dev/null || true
RUN find . -name "*.jar" -exec cp {} /usr/local/tomcat/webapps/ROOT/WEB-INF/lib/ \; 2>/dev/null || true
RUN ls -la /usr/local/tomcat/webapps/ROOT/
EXPOSE 8080
CMD ["catalina.sh", "run"]
