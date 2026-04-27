FROM node:20-alpine

WORKDIR /app

# Copy app files
COPY package.json ./
COPY index.js ./
COPY assets ./assets

# No npm install needed — bot uses zero dependencies (built-in fetch/FormData/Blob).

CMD ["node", "index.js"]
