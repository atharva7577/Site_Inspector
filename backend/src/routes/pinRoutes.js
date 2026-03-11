const express = require('express');
const {
  createPin,
  getPinsBySiteVisit,
  updatePin,
  deletePin,
  addPinPhoto
} = require('../controllers/pinController');
const authMiddleware = require('../middleware/auth');
const upload = require('../middleware/upload');

const router = express.Router();

router.use(authMiddleware);

router.post('/', createPin);
router.get('/sitevisit/:siteVisitId', getPinsBySiteVisit);
router.put('/:id', updatePin);
router.delete('/:id', deletePin);
router.post('/photo', upload.single('photo'), addPinPhoto);

module.exports = router;
