// const Item = require('../models/Items');
const { ItemModel } = require('../models/Items');

const addItem = async (req, res) => {
    const { name, status } = req.body;

    if (!name) {
        return res.status(400).json({ message: 'Item name is required' });
    }

    try {
        const newItem = new ItemModel({
            name,
            status: status || 'Pending'
        });

        await newItem.save();
        res.status(201).json(newItem);
    } catch (err) {
        console.error('Error adding item:', err.message);
        res.status(500).send('Server error');
    }
};

const getAllItems = async (req, res) => {
    try {
        const items = await ItemModel.find().sort({ name: 1 });
        res.json(items);
    } catch (err) {
        console.error('Error fetching items:', err.message);
        res.status(500).send('Server error');
    }
};

const getItemById = async (req, res) => {
    try {
        const item = await ItemModel.findById(req.params.id);

        if (!item) {
            return res.status(404).json({ message: 'Item not found' });
        }

        res.json(item);
    } catch (err) {
        console.error('Error fetching item:', err.message);
        res.status(500).send('Server error');
    }
};

const updateItem = async (req, res) => {
    const { name, status } = req.body;

    try {
        const item = await ItemModel.findById(req.params.id);

        if (!item) {
            return res.status(404).json({ message: 'Item not found' });
        }

        if (name) item.name = name;
        if (status) item.status = status;

        await item.save();
        res.json(item);
    } catch (err) {
        console.error('Error updating item:', err.message);
        res.status(500).send('Server error');
    }
};

const deleteItem = async (req, res) => {
    try {
        const item = await ItemModel.findByIdAndDelete(req.params.id);

        if (!item) {
            return res.status(404).json({ message: 'Item not found' });
        }

        res.json({ message: 'Item deleted successfully' });
    } catch (err) {
        console.error('Error deleting item:', err.message);
        res.status(500).send('Server error');
    }
};

module.exports = {
    addItem,
    getAllItems,
    getItemById,
    updateItem,
    deleteItem
};
