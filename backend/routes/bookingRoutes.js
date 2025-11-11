const express = require('express');
const router = express.Router();
const { body, validationResult } = require('express-validator');
const mongoose = require('mongoose');
const Booking = require('../models/Booking');
const Movie = require('../models/Movie');

// Validation middleware
const bookingValidation = [
  body('movieId').isMongoId().withMessage('Invalid movie ID'),
  body('showtimeId').notEmpty().withMessage('Showtime ID is required'),
  body('userDetails.name').trim().notEmpty().withMessage('Name is required'),
  body('userDetails.email').isEmail().withMessage('Valid email is required'),
  body('userDetails.phone').matches(/^[0-9]{10}$/).withMessage('Valid 10-digit phone number is required'),
  body('selectedSeats').isArray({ min: 1, max: 10 }).withMessage('Select 1-10 seats'),
];

// POST - Create booking with seat locking
router.post('/', bookingValidation, async (req, res) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ success: false, errors: errors.array() });
  }

  const session = await mongoose.startSession();
  session.startTransaction();

  try {
    const { movieId, showtimeId, userDetails, selectedSeats } = req.body;

    // Find movie and showtime
    const movie = await Movie.findById(movieId).session(session);
    if (!movie) {
      await session.abortTransaction();
      return res.status(404).json({ success: false, message: 'Movie not found' });
    }

    const showtime = movie.showtimes.id(showtimeId);
    if (!showtime) {
      await session.abortTransaction();
      return res.status(404).json({ success: false, message: 'Showtime not found' });
    }

    // Check if seats are available
    const unavailableSeats = selectedSeats.filter(seat =>
      showtime.bookedSeats.includes(seat)
    );

    if (unavailableSeats.length > 0) {
      await session.abortTransaction();
      return res.status(409).json({
        success: false,
        message: 'Some seats are already booked',
        unavailableSeats
      });
    }

    // Check temporary locks (bookings in last 5 minutes)
    const recentBookings = await Booking.find({
      movieId,
      showtimeId,
      bookingDate: { $gte: new Date(Date.now() - 5 * 60 * 1000) },
      bookingStatus: 'confirmed'
    }).session(session);

    const lockedSeats = recentBookings.flatMap(b => b.selectedSeats);
    const conflictingSeats = selectedSeats.filter(seat => lockedSeats.includes(seat));

    if (conflictingSeats.length > 0) {
      await session.abortTransaction();
      return res.status(409).json({
        success: false,
        message: 'Some seats are temporarily locked',
        conflictingSeats
      });
    }

    // Calculate total amount
    const totalAmount = selectedSeats.length * movie.price;

    // Create booking
    const booking = new Booking({
      movieId,
      showtimeId,
      userDetails,
      selectedSeats,
      totalAmount,
      transactionId: `TXN${Date.now()}${Math.random().toString(36).substr(2, 9).toUpperCase()}`
    });

    await booking.save({ session });

    // Update movie showtime - add booked seats
    showtime.bookedSeats.push(...selectedSeats);
    showtime.availableSeats -= selectedSeats.length;
    await movie.save({ session });

    await session.commitTransaction();

    res.status(201).json({
      success: true,
      data: booking,
      message: 'Booking created successfully'
    });

  } catch (error) {
    await session.abortTransaction();
    console.error('Booking error:', error);
    res.status(500).json({
      success: false,
      message: 'Booking failed',
      error: error.message
    });
  } finally {
    session.endSession();
  }
});

// GET - Get user bookings by email
router.get('/user/:email', async (req, res) => {
  try {
    const bookings = await Booking.find({
      'userDetails.email': req.params.email
    })
    .populate('movieId', 'title posterUrl rating')
    .sort({ bookingDate: -1 });

    res.json({ success: true, data: bookings });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});

// GET - Get booking by ID
router.get('/:id', async (req, res) => {
  try {
    const booking = await Booking.findById(req.params.id)
      .populate('movieId', 'title posterUrl rating duration');

    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found' });
    }

    res.json({ success: true, data: booking });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});

// POST - Confirm payment
router.post('/:id/payment', async (req, res) => {
  const session = await mongoose.startSession();
  session.startTransaction();

  try {
    const { paymentMethod, paymentId } = req.body;

    const booking = await Booking.findById(req.params.id).session(session);
    if (!booking) {
      await session.abortTransaction();
      return res.status(404).json({ success: false, message: 'Booking not found' });
    }

    if (booking.paymentStatus === 'completed') {
      await session.abortTransaction();
      return res.status(400).json({
        success: false,
        message: 'Payment already completed'
      });
    }

    // Simulate payment processing
    const isPaymentSuccessful = Math.random() > 0.1; // 90% success rate

    if (isPaymentSuccessful) {
      booking.paymentStatus = 'completed';
      booking.transactionId = paymentId || booking.transactionId;
      await booking.save({ session });

      await session.commitTransaction();

      res.json({
        success: true,
        data: booking,
        message: 'Payment successful'
      });
    } else {
      booking.paymentStatus = 'failed';
      booking.bookingStatus = 'cancelled';
      await booking.save({ session });

      // Release seats
      const movie = await Movie.findById(booking.movieId).session(session);
      const showtime = movie.showtimes.id(booking.showtimeId);

      booking.selectedSeats.forEach(seat => {
        const index = showtime.bookedSeats.indexOf(seat);
        if (index > -1) {
          showtime.bookedSeats.splice(index, 1);
          showtime.availableSeats++;
        }
      });

      await movie.save({ session });
      await session.commitTransaction();

      res.status(400).json({
        success: false,
        message: 'Payment failed'
      });
    }

  } catch (error) {
    await session.abortTransaction();
    res.status(500).json({ success: false, message: error.message });
  } finally {
    session.endSession();
  }
});

// DELETE - Cancel booking
router.delete('/:id', async (req, res) => {
  const session = await mongoose.startSession();
  session.startTransaction();

  try {
    const booking = await Booking.findById(req.params.id).session(session);
    if (!booking) {
      await session.abortTransaction();
      return res.status(404).json({ success: false, message: 'Booking not found' });
    }

    if (booking.bookingStatus === 'cancelled') {
      await session.abortTransaction();
      return res.status(400).json({
        success: false,
        message: 'Booking already cancelled'
      });
    }

    // Update booking status
    booking.bookingStatus = 'cancelled';
    booking.paymentStatus = 'refunded';
    await booking.save({ session });

    // Release seats
    const movie = await Movie.findById(booking.movieId).session(session);
    const showtime = movie.showtimes.id(booking.showtimeId);

    booking.selectedSeats.forEach(seat => {
      const index = showtime.bookedSeats.indexOf(seat);
      if (index > -1) {
        showtime.bookedSeats.splice(index, 1);
        showtime.availableSeats++;
      }
    });

    await movie.save({ session });
    await session.commitTransaction();

    res.json({
      success: true,
      message: 'Booking cancelled successfully',
      data: booking
    });

  } catch (error) {
    await session.abortTransaction();
    res.status(500).json({ success: false, message: error.message });
  } finally {
    session.endSession();
  }
});

// GET - Get available seats for a showtime
router.get('/seats/:movieId/:showtimeId', async (req, res) => {
  try {
    const { movieId, showtimeId } = req.params;

    const movie = await Movie.findById(movieId);
    if (!movie) {
      return res.status(404).json({ success: false, message: 'Movie not found' });
    }

    const showtime = movie.showtimes.id(showtimeId);
    if (!showtime) {
      return res.status(404).json({ success: false, message: 'Showtime not found' });
    }

    // Get temporarily locked seats (active bookings)
    const activeBookings = await Booking.find({
      movieId,
      showtimeId,
      bookingStatus: 'confirmed',
      bookingDate: { $gte: new Date(Date.now() - 5 * 60 * 1000) }
    });

    const lockedSeats = activeBookings.flatMap(b => b.selectedSeats);
    const allBookedSeats = [...new Set([...showtime.bookedSeats, ...lockedSeats])];

    res.json({
      success: true,
      data: {
        availableSeats: showtime.availableSeats,
        bookedSeats: allBookedSeats,
        totalSeats: 64
      }
    });

  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});

module.exports = router;