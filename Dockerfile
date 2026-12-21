FROM node:26.15.1-alpine AS build

WORKDIR /app
COPY . .
RUN npm install --verbose

CMD ["npm", "start"]

