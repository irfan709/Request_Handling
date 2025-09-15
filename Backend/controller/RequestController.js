const Request = require('../models/Request');

const createRequest = async (req, res) => {
    const { items } = req.body;
    const io = req.app.get('io');

    if (!items || !Array.isArray(items) || items.length === 0) {
        return res.status(400).json({ message: 'Items are required to create request' });
    }

    for (const item of items) {
        if (!item.name) {
            return res.status(400).json({ message: 'Each item must have a name' });
        }
    }

    try {
        const newRequest = new Request({
            user: req.user.id,
            items: items.map(item => ({
                name: item.name,
                status: 'Pending'
            })),
            status: 'Pending',
            createdAt: new Date()
        });

        await newRequest.save();
        await newRequest.populate('user', 'username email');

        io.to('admin').emit('newRequest', {
            type: 'NEW_REQUEST',
            request: newRequest,
            message: `New request created by ${newRequest.user.username}`,
            userId: req.user.id
        });

        io.to(`user_${req.user.id}`).emit('requestUpdate', {
            type: 'REQUEST_CREATED',
            request: newRequest,
            message: 'Your request has been created successfully'
        });

        res.status(201).json(newRequest);
    } catch (err) {
        console.error('Error creating request:', err.message);
        res.status(500).send('Server error');
    }
};

const getUserRequests = async (req, res) => {
    try {
        const requests = await Request.find({ user: req.user.id })
            .sort({ createdAt: -1 })
            .populate('user', 'username email');
        res.json(requests);
    } catch (err) {
        console.error('Error fetching user requests:', err.message);
        res.status(500).send('Server error');
    }
};

const getRequestById = async (req, res) => {
    const requestId = req.params.id;

    try {
        const request = await Request.findOne({ _id: requestId, user: req.user.id });

        if (!request) {
            return res.status(404).json({ message: 'Request not found' });
        }

        res.json(request);
    } catch (err) {
        console.error('Error fetching request:', err.message);
        if (err.kind === 'ObjectId') {
            return res.status(400).json({ message: 'Invalid request ID' });
        }
        res.status(500).send('Server error');
    }
};

module.exports = {
    createRequest,
    getUserRequests,
    getRequestById
};
