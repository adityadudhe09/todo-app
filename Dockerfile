FROM node:22

WORKDIR /app

COPY .npmrc ./

COPY backend/package*.json ./backend/
# The repository disables install scripts, so build the SQLite native module explicitly.
RUN cd backend && npm ci && cd node_modules/sqlite3 && ../.bin/node-gyp rebuild

COPY client/package*.json ./client/
RUN cd client && npm ci

COPY backend ./backend
COPY client ./client

RUN cd client && npm run build && cp -r dist/. ../backend/src/static/

WORKDIR /app/backend

EXPOSE 3000
VOLUME ["/etc/todos"]

CMD ["node", "src/index.js"]

