FROM postgres:16-alpine
RUN apk add --no-cache tzdata
ENV TZ=Europe/Minsk

COPY ./init/ /docker-entrypoint-initdb.d/

EXPOSE 5432