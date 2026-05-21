FROM node:20-alpine
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
# For hackathon simplicity we use ts-node to run directly
EXPOSE 3000
CMD ["npx", "ts-node", "src/server.ts"]
