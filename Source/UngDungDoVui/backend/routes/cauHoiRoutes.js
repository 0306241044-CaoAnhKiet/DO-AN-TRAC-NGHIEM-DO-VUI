const express = require('express');
const router = express.Router();

const controller = require('../controllers/cauHoiController');

router.get('/', (req, res) => controller.getAll(req, res));
router.post('/', (req, res) => controller.insert(req, res));
router.put('/:id', (req, res) => controller.update(req, res));
router.delete('/:id', (req, res) => controller.delete(req, res));

module.exports = router;