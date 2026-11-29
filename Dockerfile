FROM node:22

ENV MONGO_DB_USERNAME=admin \
    MONGO_DB_PWD=password

WORKDIR my-application/

COPY /app/package*.json ./

RUN npm install

COPY app/ .

EXPOSE 3000

CMD ["node","server.js"]
