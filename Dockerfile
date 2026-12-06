FROM tomcat:9-jdk17
WORKDIR /app
COPY . .
RUN rm -rf /usr/local/tomcat/webapps/ROOT && mkdir -p /usr/local/tomcat/webapps/ROOT
RUN if [ -d web ]; then cp -r web/* /usr/local/tomcat/webapps/ROOT/; elif [ -d WebContent ]; then cp -r WebContent/* /usr/local/tomcat/webapps/ROOT/; else cp -r . /usr/local/tomcat/webapps/ROOT/; fi
RUN if [ -d src ]; then mkdir -p /usr/local/tomcat/webapps/ROOT/WEB-INF/classes && find src -name "*.java" > /tmp/sources.txt && javac -cp "/usr/local/tomcat/lib/*:/usr/local/tomcat/webapps/ROOT/WEB-INF/lib/*" -d /usr/local/tomcat/webapps/ROOT/WEB-INF/classes @/tmp/sources.txt || echo "sem java para compilar"; fi
EXPOSE 8080
CMD ["catalina.sh", "run"]
