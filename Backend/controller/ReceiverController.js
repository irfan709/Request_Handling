const Request = require('../models/Request');

const getPendingRequests = async (req, res) => {
    try {
        const requests = await Request.find({ status: 'Pending' }).populate('user', 'username email');
        res.json(requests);
    } catch (err) {
        console.error('Error fetching pending requests:', err.message);
        res.status(500).send('Server error');
    }
};

const getRequestById = async (req, res) => {
    try {
        const request = await Request.findById(req.params.id).populate('user', 'username email');

        if (!request) {
            return res.status(404).json({ message: 'Request not found' });
        }
        
        res.json(request);
    } catch (err) {
        console.error('Error fetching request:', err.message);
        res.status(500).send('Server error');
    }
};

const confirmRequestItems = async (req, res) => {
    const io = req.app.get('io');

    try {
        const request = await Request.findById(req.params.id).populate('user', '_id username');

        if (!request) {
            return res.status(404).json({ message: 'Request not found' });
        }

        const { items: updatedItems } = req.body;

        if (!Array.isArray(updatedItems)) {
            return res.status(400).json({ message: 'Items must be an array' });
        }

        const previousStatus = request.status;
        const previousItemStatuses = request.items.map(item => ({
            id: item._id.toString(),
            status: item.status
        }));

        const statusMap = new Map();
        updatedItems.forEach(item => {
            statusMap.set(item._id.toString(), item.status);
        });

        request.items.forEach(item => {
            const itemIdStr = item._id.toString();
            if (statusMap.has(itemIdStr)) {
                item.status = statusMap.get(itemIdStr);
            }
        });

        const allAvailable = request.items.every(item => item.status === 'Available');
        const anyUnavailable = request.items.some(item => item.status === 'Not Available');
        const anyPending = request.items.some(item => item.status === 'Pending');

        if (allAvailable) {
            request.status = 'Confirmed';
        } else if (anyUnavailable) {
            request.status = 'Partially Fulfilled';
            request.items.forEach(item => {
                if (item.status === 'Not Available') {
                    item.status = 'Reassigned';
                }
            });
        } else if (anyPending) {
            request.status = 'Pending';
        }

        await request.save();

        const statusChanges = [];
        request.items.forEach((item) => {
            const previousItem = previousItemStatuses.find(prev => prev.id.toString() === item._id.toString());
            if (previousItem && previousItem.status !== item.status) {
                statusChanges.push({
                    itemName: item.name,
                    fromStatus: previousItem.status,
                    toStatus: item.status
                });
            }
        });

        io.to(`user_${request.user._id}`).emit('requestUpdate', {
            type: 'STATUS_UPDATE',
            requestId: request._id,
            request: request,
            previousStatus: previousStatus,
            newStatus: request.status,
            statusChanges: statusChanges,
            processedBy: req.user?.username || 'Admin',
            message: `Your request status has been updated to ${request.status}`
        });

        io.to('admin').emit('adminUpdate', {
            type: 'REQUEST_PROCESSED',
            requestId: request._id,
            request: request,
            processedBy: req.user?.username || 'Admin',
            previousStatus: previousStatus,
            newStatus: request.status,
            message: `Request ${request._id} has been processed by ${req.user?.username || 'Admin'}`
        });

        res.json({ message: 'Request updated successfully', request });
    } catch (err) {
        console.error('Error confirming request items:', err.message);
        res.status(500).send('Server error');
    }
};

module.exports = {
    getPendingRequests,
    getRequestById,
    confirmRequestItems
};
