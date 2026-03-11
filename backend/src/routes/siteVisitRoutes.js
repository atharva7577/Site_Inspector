const express = require('express');
const {
  createSiteVisit,
  getSiteVisitsByProject,
  getSiteVisitById,
  deleteSiteVisit
} = require('../controllers/siteVisitController');
const authMiddleware = require('../middleware/auth');

const router = express.Router();

router.use(authMiddleware);

router.post('/', createSiteVisit);
router.get('/project/:projectId', getSiteVisitsByProject);
router.get('/:id', getSiteVisitById);
router.delete('/:id', deleteSiteVisit);

module.exports = router;
