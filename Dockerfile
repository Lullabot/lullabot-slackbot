FROM node:26.14.0-alpine AS build

WORKDIR /app
COPY . .
RUN npm install --verbose

CMD ["npm", "start"]

