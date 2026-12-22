const express = require('express');
const userRoutes = require('./routes/user.routes');
const errorHandler = require('./middlewares/errorHandler');

const app = express();

app.use(express.json());
app.use('/api/users', userRoutes);

// centralized error handler
app.use(errorHandler);

module.exports = app;