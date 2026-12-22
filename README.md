# Scalable Node.js REST API – Express + MongoDB Layered Architecture (Controller–Service–Model)

> A **production-style Node.js REST API boilerplate** using **Express 5, MongoDB and Mongoose 9**, organized in a **layered architecture**: routes → controllers → services → models. It includes **centralized error-handling middleware**, an app/server split that makes testing easier, and environment-based configuration. A solid base for **scalable backend APIs** and **MERN stack** projects.

![Node.js](https://img.shields.io/badge/Node.js-18%2B-339933?logo=node.js&logoColor=white)
![Express](https://img.shields.io/badge/Express-5-000000?logo=express&logoColor=white)
![MongoDB](https://img.shields.io/badge/MongoDB-Mongoose%209-47A248?logo=mongodb&logoColor=white)
![Architecture](https://img.shields.io/badge/Architecture-Layered-blueviolet)

---

## Table of Contents

- [Overview](#overview)
- [Screenshots](#screenshots)
- [Why Layered Architecture?](#why-layered-architecture)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Quick Start](#quick-start)
- [API Reference](#api-reference)
- [Project Structure](#project-structure)
- [Architecture & Flow Diagrams](#architecture--flow-diagrams)
- [Extending the API](#extending-the-api)
- [Roadmap](#roadmap)
- [Author](#author)

---

## Overview

Most beginner Express apps put database calls straight into route handlers, which quickly becomes hard to maintain. This project shows a **scalable folder structure** in which each layer has one responsibility, so features are easy to add, test and refactor.

## Screenshots

<table>
  <tr>
    <td width="50%" align="center"><img src="screenshots/create-user.png" alt="Starting the scalable Node.js API and creating a user" width="100%"><br><sub>Startup and <code>POST /api/users</code> (<code>201</code>)</sub></td>
    <td width="50%" align="center"><img src="screenshots/list-and-errors.png" alt="Listing users and centralized error handler response" width="100%"><br><sub><code>GET /api/users</code> and a validation error from the error middleware</sub></td>
  </tr>
</table>

> Real requests and responses, captured against a local MongoDB instance.

## Why Layered Architecture?

| Layer | File | Responsibility |
| --- | --- | --- |
| **Entry** | `server.js` | Loads env, connects the DB, starts the HTTP server |
| **App** | `src/app.js` | Builds the Express app: middleware, routes, error handler (no `listen`, so it is easy to test) |
| **Routes** | `src/routes/*.routes.js` | Maps URLs and HTTP verbs to controllers |
| **Controllers** | `src/controllers/*.controller.js` | Reads the request, calls services, shapes the response, forwards errors with `next()` |
| **Services** | `src/services/*.service.js` | Business logic and data access; no `req` or `res` |
| **Models** | `src/models/*.model.js` | Mongoose schemas and validation |
| **Middlewares** | `src/middlewares/errorHandler.js` | One place for JSON error responses |
| **Config** | `src/config/db.js` | Database connection; exits on failure |

## Features

- 🧱 **Separation of concerns** across routes, controllers, services and models
- 🛑 **Centralized error handling**: controllers call `next(error)` and one middleware responds
- 🧪 **Testable**: `app.js` exports the app without starting the server (ready for Supertest)
- 🍃 **Mongoose schema** with `required`, `unique` and automatic timestamps
- 🔐 **dotenv** configuration with a `PORT` fallback of `5000`
- 🔁 **nodemon** for development (`npm run dev`)

## Tech Stack

| Tool | Version | Role |
| --- | --- | --- |
| Node.js | 18+ | Runtime |
| Express | 5 | HTTP framework |
| Mongoose | 9 | MongoDB ODM |
| dotenv | 17 | Environment config |
| nodemon | 3 | Dev auto-reload |

## Quick Start

```bash
git clone https://github.com/Mian-Basam/scalable-node-express-mongodb-api.git
cd scalable-node-express-mongodb-api
chmod +x run.sh
./run.sh        # first run creates .env from .env.example; set MONGO_URI
./run.sh        # installs dependencies and starts with nodemon
```

| Command | What it does |
| --- | --- |
| `./run.sh` | Check Node and `.env`, install dependencies, start with nodemon |
| `./run.sh start` | Start with plain `node server.js` |

Or manually:

```bash
npm install
cp .env.example .env
npm run dev
```

### Environment variables

| Variable | Required | Default | Example |
| --- | :---: | --- | --- |
| `MONGO_URI` | ✅ | – | `mongodb://127.0.0.1:27017/scalable-api` |
| `PORT` | ❌ | `5000` | `5000` |

## API Reference

Base URL: `http://localhost:5000/api/users`

| Method | Endpoint | Description | Body | Response |
| --- | --- | --- | --- | --- |
| `POST` | `/api/users` | Create a user | `{ "name": "Ali", "email": "ali@example.com", "age": 25 }` | `201` + user JSON |
| `GET` | `/api/users` | List users | – | `200` + array |

Errors (validation, duplicate email and so on) return:

```json
{ "message": "E11000 duplicate key error ..." }
```

### Example

```bash
curl -X POST http://localhost:5000/api/users \
  -H "Content-Type: application/json" \
  -d '{"name":"Ali","email":"ali@example.com","age":25}'

curl http://localhost:5000/api/users
```

## Project Structure

```
scalable-node-express-mongodb-api/
├── server.js                         # Bootstrap: dotenv → connectDB → app.listen
├── src/
│   ├── app.js                        # Express app: json parser, routes, error handler
│   ├── config/
│   │   └── db.js                     # mongoose.connect + process.exit(1) on failure
│   ├── routes/
│   │   └── user.routes.js            # POST /, GET /
│   ├── controllers/
│   │   └── user.controller.js        # createUser, getUsers → next(error) on failure
│   ├── services/
│   │   └── user.service.js           # createUser, getAllUsers, getUserById
│   ├── models/
│   │   └── user.model.js             # name (req), email (req, unique), age, timestamps
│   └── middlewares/
│       └── errorHandler.js           # 500 + { message }
├── .env.example
├── .gitignore
├── package.json
└── run.sh                            # One-command launcher
```

## Architecture & Flow Diagrams

### Layered architecture

```mermaid
flowchart TB
    Client[Client: Postman / Frontend] -->|HTTP| App[src/app.js: Express]
    App --> JSON[express.json]
    JSON --> Routes[routes/user.routes.js]
    Routes --> Ctrl[controllers/user.controller.js]
    Ctrl --> Svc[services/user.service.js]
    Svc --> Model[models/user.model.js]
    Model <--> DB[(MongoDB)]
    Ctrl -. "next(error)" .-> Err[middlewares/errorHandler.js]
    Err -->|500 JSON| Client
    Ctrl -->|201 / 200 JSON| Client
```

### Request lifecycle: create user

```mermaid
sequenceDiagram
    participant C as Client
    participant R as Router
    participant Ct as Controller
    participant S as Service
    participant M as User Model
    participant DB as MongoDB
    participant EH as Error Handler

    C->>R: POST /api/users {name, email, age}
    R->>Ct: createUser(req, res, next)
    Ct->>S: userService.createUser(req.body)
    S->>M: User.create(data)
    M->>DB: insertOne
    alt valid
        DB-->>M: document
        M-->>S: user
        S-->>Ct: user
        Ct-->>C: 201 + user JSON
    else validation / duplicate error
        DB-->>M: error
        M-->>Ct: throws
        Ct->>EH: next(error)
        EH-->>C: 500 { message }
    end
```

### Startup

```mermaid
flowchart LR
    A([node server.js]) --> B[dotenv.config]
    B --> C[connectDB]
    C -->|fail| X[process.exit 1]
    C -->|ok| D[MongoDB Connected]
    B --> E["app.listen(PORT or 5000)"]
```

## Extending the API

To add a new resource (for example `Product`):

1. `src/models/product.model.js`: define the schema
2. `src/services/product.service.js`: write the data logic
3. `src/controllers/product.controller.js`: write the request handlers
4. `src/routes/product.routes.js`: wire up the routes
5. `src/app.js`: `app.use('/api/products', productRoutes)`

## Roadmap

- [ ] `GET /api/users/:id`, `PUT`, `DELETE` endpoints (`getUserById` already exists in the service)
- [ ] Map validation errors to `400` and duplicate keys to `409`
- [ ] Request validation middleware
- [ ] Jest + Supertest tests using the exported `app`
- [ ] Docker and docker-compose with MongoDB

## Author

**Mian Basam**: [GitHub @Mian-Basam](https://github.com/Mian-Basam)

⭐ Star the repo if it helps you structure your Node.js backend!

---

**Keywords:** scalable node js api, express folder structure, layered architecture node js, controller service repository pattern, express error handling middleware, mongoose rest api, node js boilerplate, express 5 mongodb, mern backend architecture, clean architecture javascript
