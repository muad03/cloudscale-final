# Small official Node.js image
FROM node:24-alpine

# All the next commands run inside this folder
WORKDIR /app

# Copy the dependency list first, so Docker can reuse this layer
# when only the code changes
COPY package*.json ./
RUN npm ci --omit=dev

# Copy the application code
COPY . .

# The pipeline passes the commit id here, and the page shows it
ARG APP_VERSION=local
ENV APP_VERSION=$APP_VERSION

# Run as a normal user, not as root
USER node

# Documents the port the app listens on
EXPOSE 3000

# The command that runs when the container starts
CMD ["node", "server.js"]
