
const express = require('express');
const router = express.Router();

const chuDeController = require('../controllers/chuDeController');


router.get('/', chuDeController.getAll);


router.get('/:id', chuDeController.getById);


router.post('/', chuDeController.create);


router.put('/:id', chuDeController.update);


router.delete('/:id', chuDeController.remove);

module.exports = router;
