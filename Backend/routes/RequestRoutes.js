const express = require('express');
const router = express.Router();
const {
    createRequest,
    getUserRequests,
    getRequestById
} = require('../controller/RequestController');
const auth  = require('../middleware/auth');
const roles = require('../middleware/role');


router.post('/', auth, roles('end user'), createRequest);
router.get('/', auth, roles('end user'), getUserRequests);
router.get('/:id', auth, roles('end user'), getRequestById);

module.exports = router;
