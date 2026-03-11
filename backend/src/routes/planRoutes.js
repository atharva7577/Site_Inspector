const express = require('express');
const {
  uploadPlan,
  getPlansByProject,
  deletePlan
} = require('../controllers/planController');
const authMiddleware = require('../middleware/auth');
const upload = require('../middleware/upload');

const router = express.Router();

router.use(authMiddleware);

router.post('/', upload.single('planImage'), uploadPlan);
router.get('/project/:projectId', getPlansByProject);
router.delete('/:id', deletePlan);

module.exports = router;
