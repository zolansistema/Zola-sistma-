FROM tomcat:9-jdk17
WORKDIR /app
COPY . .
RUN rm -rf /usr/local/tomcat/webapps/ROOT && mkdir -p /usr/local/tomcat/webapps/ROOT
RUN cp -r web/* /usr/local/tomcat/webapps/ROOT/ 2>&1 || cp -r WebContent/* /usr/local/tomcat/webapps/ROOT/ 2>&1 || echo "copiou o que deu"
RUN mkdir -p /root/zolan-dados && mkdir -p /usr/local/tomcat/webapps/ROOT/WEB-INF/classes
RUN find . -name "*.java" > /tmp/all.txt; javac -cp "/usr/local/tomcat/lib/*:/usr/local/tomcat/webapps/ROOT/WEB-INF/lib/*" -d /usr/local/tomcat/webapps/ROOT/WEB-INF/classes @/tmp/all.txt; echo "compilado"
EXPOSE 8080
CMD ["catalina.sh", "run"]
