const express = require('express');
const router = express.Router();
const controller = require('../controllers/capBacController');

router.get('/', controller.getAll);
router.post('/', controller.create);
router.put('/:id', controller.update);
router.delete('/:id', controller.remove);
router.get('/nguoi-dung', controller.getUsers);
router.put('/nguoi-dung/:id/diem', controller.updateUserPoints);
router.post('/reset-mua-moi', controller.resetSeason);

module.exports = router;
