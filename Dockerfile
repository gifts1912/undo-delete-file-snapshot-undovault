FROM node:24-alpine

WORKDIR /app

RUN npm install -g undo-delete-file-snapshot-undovault-mcp@latest

ENTRYPOINT ["undovault", "mcp"]
