// backend/server.js
require('dotenv').config();
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const movieRoutes = require('./routes/movieRoutes');
const bookingRoutes = require('./routes/bookingRoutes');

const app = express();

// Middleware
app.use(cors());
app.use(express.json());

// MongoDB Connection
mongoose.connect(process.env.MONGODB_URI, {
  useNewUrlParser: true,
  useUnifiedTopology: true,
})
.then(() => console.log('✅ MongoDB Connected'))
.catch(err => console.error('❌ MongoDB Connection Error:', err));

// Routes
app.use('/api/movies', movieRoutes);
app.use('/api/bookings', bookingRoutes);

// Health Check
app.get('/health', (req, res) => {
  res.json({ status: 'Server is running', timestamp: new Date() });
});

// Error Handler
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({
    success: false,
    message: 'Something went wrong!',
    error: process.env.NODE_ENV === 'development' ? err.message : undefined
  });
});

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
  console.log(`🚀 Server running on port ${PORT}`);
});

// backend/models/Movie.js
const mongoose = require('mongoose');

const showtimeSchema = new mongoose.Schema({
  time: { type: String, required: true },
  date: { type: Date, required: true },
  availableSeats: { type: Number, default: 64 },
  bookedSeats: [{ type: String }], // ['A1', 'A2', etc.]
});

const movieSchema = new mongoose.Schema({
  title: { type: String, required: true },
  description: { type: String, required: true },
  genre: [{ type: String, required: true }],
  rating: { type: Number, min: 0, max: 10, default: 0 },
  posterUrl: { type: String, required: true },
  backdropUrl: String,
  duration: { type: Number, required: true }, // in minutes
  releaseDate: Date,
  language: String,
  price: { type: Number, default: 250 }, // ticket price
  showtimes: [showtimeSchema],
  createdAt: { type: Date, default: Date.now }
});

movieSchema.index({ title: 'text', description: 'text' });

module.exports = mongoose.model('Movie', movieSchema);

// backend/routes/movieRoutes.js
const express = require('express');
const router = express.Router();
const Movie = require('../models/Movie');

// GET all movies with pagination, search, and filter
router.get('/', async (req, res) => {
  try {
    const { page = 1, limit = 20, search = '', genre = '' } = req.query;

    const query = {};

    // Search by title
    if (search) {
      query.$text = { $search: search };
    }

    // Filter by genre
    if (genre) {
      query.genre = { $in: [genre] };
    }

    const movies = await Movie.find(query)
      .select('-showtimes.bookedSeats') // Don't send booked seats in list view
      .limit(limit * 1)
      .skip((page - 1) * limit)
      .sort({ createdAt: -1 });

    const count = await Movie.countDocuments(query);

    res.json({
      success: true,
      data: movies,
      totalPages: Math.ceil(count / limit),
      currentPage: page,
      total: count
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});

// GET movie by ID
router.get('/:id', async (req, res) => {
  try {
    const movie = await Movie.findById(req.params.id);
    if (!movie) {
      return res.status(404).json({ success: false, message: 'Movie not found' });
    }
    res.json({ success: true, data: movie });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});

// GET available genres
router.get('/filters/genres', async (req, res) => {
  try {
    const genres = await Movie.distinct('genre');
    res.json({ success: true, data: genres });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});

// POST create movie (Admin only - add auth middleware in production)
router.post('/', async (req, res) => {
  try {
    const movie = new Movie(req.body);
    await movie.save();
    res.status(201).json({ success: true, data: movie });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
});

module.exports = router;