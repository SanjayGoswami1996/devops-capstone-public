# Use the alpine version of node as per project guidelines
FROM node:18-alpine

# Create app directory
WORKDIR /usr/src/app

# Copy package.json (and package-lock.json if available)
# This allows us to cache the 'npm install' layer
COPY package*.json ./

# Install dependencies defined in your package.json
RUN npm install

# Bundle your app source (this includes your server.js)
COPY . .

# Your server.js is configured to listen on PORT 8081
EXPOSE 8081

# Command to run the application using the start script in package.json
CMD [ "npm", "start" ]