FROM tomcat:9-jdk17
WORKDIR /app
COPY . .
RUN rm -rf /usr/local/tomcat/webapps/ROOT && mkdir -p /usr/local/tomcat/webapps/ROOT
RUN cp -r web/* /usr/local/tomcat/webapps/ROOT/ 2>&1 || cp -r WebContent/* /usr/local/tomcat/webapps/ROOT/
RUN mkdir -p /root/zolan-dados && mkdir -p /usr/local/tomcat/webapps/ROOT/WEB-INF/classes && chmod -R 777 /root/zolan-dados
RUN find . -name "*.java" > /tmp/all.txt && echo "--- ARQUIVOS JAVA ---" && cat /tmp/all.txt && javac -cp "/usr/local/tomcat/lib/*:/usr/local/tomcat/webapps/ROOT/WEB-INF/lib/*" -d /usr/local/tomcat/webapps/ROOT/WEB-INF/classes @/tmp/all.txt && echo "=== COMPILOU OK ===" || echo "=== ERRO COMPILACAO ==="
RUN ls -lh /usr/local/tomcat/webapps/ROOT/WEB-INF/classes/prova_2/ && echo "--- WEB.XML ---" && cat /usr/local/tomcat/webapps/ROOT/WEB-INF/web.xml | head -n 100
EXPOSE 8080
CMD ["catalina.sh", "run"]
