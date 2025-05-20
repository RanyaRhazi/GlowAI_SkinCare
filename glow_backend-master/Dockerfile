FROM node:18-slim

WORKDIR /usr/src/app
COPY package*.json ./
RUN npm install
RUN npm install sharp
COPY . .
EXPOSE 5000
CMD ["node", "server.js"]