const express = require('express');
const { generateReport } = require('../controllers/reportController');
const authMiddleware = require('../middleware/auth');

const router = express.Router();

router.use(authMiddleware);

router.get('/generate/:siteVisitId', generateReport);

module.exports = router;
