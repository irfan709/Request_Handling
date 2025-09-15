const mongoose = require('mongoose');
const { ItemSchema } = require('./Items');

const RequestSchema = new mongoose.Schema({
    user: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'User',
        required: true
    },
    items: [ItemSchema],
    status: {
        type: String,
        enum: ['Pending', 'Confirmed', 'Partially Fulfilled'],
        default: 'Pending'
    },
    createdAt: {
        type: Date,
        default: Date.now
    },
});

module.exports = mongoose.model('Request', RequestSchema);