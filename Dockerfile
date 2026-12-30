FROM tomcat:9.0-jdk17

# Malaysia time, so "today" and payment deadlines use local dates
ENV TZ=Asia/Kuala_Lumpur
ENV JAVA_OPTS="-Duser.timezone=Asia/Kuala_Lumpur"

# Remove Tomcat's sample apps
RUN rm -rf /usr/local/tomcat/webapps/*

# Render expects the website on port 10000
RUN sed -i 's/port="8080"/port="10000"/' /usr/local/tomcat/conf/server.xml

# Your website, opened at the main link (no project name in the URL)
COPY dist/ExploreMalaysiaWithKamini.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 10000
CMD ["catalina.sh", "run"]