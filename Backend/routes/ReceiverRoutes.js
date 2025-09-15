const express = require('express');
const router = express.Router();
const {
    getPendingRequests,
    getRequestById,
    confirmRequestItems
} = require('../controller/ReceiverController');
const auth = require('../middleware/auth');
const roles = require('../middleware/role');

router.get('/pending', auth, roles('receiver'), getPendingRequests);
router.get('/:id', auth, roles('receiver'), getRequestById);
router.put('/:id/confirm', auth, roles('receiver'), confirmRequestItems);

module.exports = router;
