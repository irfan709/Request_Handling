const mongoose = require('mongoose');

const ItemSchema = new mongoose.Schema({
    name: {
        type: String,
        required: true
    },
    status: {
        type: String,
        enum: ['Pending', 'Available', 'Not Available', 'Reassigned'],
        default: 'Pending'
    }
});

const ItemModel = mongoose.model('Item', ItemSchema);

module.exports = {
    ItemSchema,
    ItemModel
};
