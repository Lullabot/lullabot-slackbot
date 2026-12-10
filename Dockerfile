FROM node:24.23.0-alpine AS build

WORKDIR /app
COPY . .
RUN npm install --verbose

CMD ["npm", "start"]

