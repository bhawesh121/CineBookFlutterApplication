import 'package:flutter/material.dart';
import '../models/seat.dart';
import '../utils/constants.dart';

class SeatWidget extends StatelessWidget {
  final Seat seat;
  final VoidCallback onTap;
  final double size;

  const SeatWidget({
    Key? key,
    required this.seat,
    required this.onTap,
    this.size = 32.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: seat.isOccupied ? null : onTap,
      child: AnimatedContainer(
        duration: AppConstants.animationDuration,
        width: size,
        height: size,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: _getColor(),
          borderRadius: BorderRadius.circular(6),
          boxShadow: seat.isSelected
              ? [
            BoxShadow(
              color: AppColors.seatSelected.withOpacity(0.4),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ]
              : null,
        ),
        child: Center(
          child: Icon(
            Icons.event_seat,
            size: size * 0.5,
            color: _getIconColor(),
          ),
        ),
      ),
    );
  }

  Color _getColor() {
    switch (seat.status) {
      case SeatStatus.available:
        return AppColors.seatAvailable;
      case SeatStatus.selected:
        return AppColors.seatSelected;
      case SeatStatus.occupied:
        return AppColors.seatOccupied;
    }
  }

  Color _getIconColor() {
    if (seat.isOccupied) {
      return Colors.white.withOpacity(0.5);
    }
    return Colors.white;
  }
}

class SeatLegend extends StatelessWidget {
  const SeatLegend({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _LegendItem(
          color: AppColors.seatAvailable,
          label: AppStrings.available,
        ),
        _LegendItem(
          color: AppColors.seatSelected,
          label: AppStrings.selected,
        ),
        _LegendItem(
          color: AppColors.seatOccupied,
          label: AppStrings.occupied,
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Center(
            child: Icon(
              Icons.event_seat,
              size: 12,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: AppSizes.paddingSM),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppSizes.fontXS,
          ),
        ),
      ],
    );
  }
}

class SeatGrid extends StatelessWidget {
  final List<List<Seat>> seats;
  final Function(Seat) onSeatTap;

  const SeatGrid({
    Key? key,
    required this.seats,
    required this.onSeatTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Screen Indicator
        Container(
          margin: const EdgeInsets.only(bottom: AppSizes.paddingLG),
          padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingSM),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.textSecondary.withOpacity(0.3),
                AppColors.textSecondary.withOpacity(0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(AppSizes.radiusMD),
          ),
          child: const Center(
            child: Text(
              'SCREEN',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),
          ),
        ),

        // Seat Grid
        Column(
          children: seats.asMap().entries.map((entry) {
            final rowIndex = entry.key;
            final row = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.paddingSM),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Row Label
                  SizedBox(
                    width: 30,
                    child: Text(
                      String.fromCharCode(65 + rowIndex),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  // Seats
                  ...row.map((seat) => SeatWidget(
                    seat: seat,
                    onTap: () => onSeatTap(seat),
                  )),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class SeatCounter extends StatelessWidget {
  final int selectedCount;
  final double totalPrice;

  const SeatCounter({
    Key? key,
    required this.selectedCount,
    required this.totalPrice,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingMD),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.radiusLG),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$selectedCount ${selectedCount == 1 ? 'Seat' : 'Seats'}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppSizes.fontSM,
                ),
              ),
              Text(
                '₹${totalPrice.toInt()}',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppSizes.font2XL,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}