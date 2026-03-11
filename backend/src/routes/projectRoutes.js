const express = require('express');
const {
  createProject,
  getAllProjects,
  getProjectById,
  updateProject,
  deleteProject
} = require('../controllers/projectController');
// const authMiddleware = require('../middleware/auth'); // Temporarily disabled for testing

const router = express.Router();

// TEMPORARY: Mock authentication for testing
// TODO: Re-enable authMiddleware before production deployment
router.use((req, res, next) => {
  // Using a mock UUID - you may need to create a test user in the database with this ID
  // Or use an existing user ID from your database
  req.user = { id: '00000000-0000-0000-0000-000000000001' }; // Mock user ID for testing
  next();
});

router.post('/', createProject);
router.get('/', getAllProjects);
router.get('/:id', getProjectById);
router.put('/:id', updateProject);
router.delete('/:id', deleteProject);

module.exports = router;
