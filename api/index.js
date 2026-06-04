const { app } = require('../backend/app');

// Export the Express app as a Vercel Serverless Function handler
module.exports = (req, res) => app(req, res);
