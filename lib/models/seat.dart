enum SeatStatus {
  available,
  selected,
  occupied,
}

class Seat {
  final String id;
  final String row;
  final int number;
  SeatStatus status;

  Seat({
    required this.id,
    required this.row,
    required this.number,
    this.status = SeatStatus.available,
  });

  factory Seat.fromId(String seatId, {SeatStatus status = SeatStatus.available}) {
    // Parse seat ID like "A1", "B5", etc.
    final row = seatId.substring(0, 1);
    final number = int.tryParse(seatId.substring(1)) ?? 0;

    return Seat(
      id: seatId,
      row: row,
      number: number,
      status: status,
    );
  }

  factory Seat.fromJson(Map<String, dynamic> json) {
    return Seat(
      id: json['id'] ?? '',
      row: json['row'] ?? '',
      number: json['number'] ?? 0,
      status: SeatStatus.values.firstWhere(
            (e) => e.toString() == json['status'],
        orElse: () => SeatStatus.available,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'row': row,
      'number': number,
      'status': status.toString(),
    };
  }

  bool get isAvailable => status == SeatStatus.available;
  bool get isSelected => status == SeatStatus.selected;
  bool get isOccupied => status == SeatStatus.occupied;

  void toggleSelection() {
    if (status == SeatStatus.available) {
      status = SeatStatus.selected;
    } else if (status == SeatStatus.selected) {
      status = SeatStatus.available;
    }
  }

  Seat copyWith({
    String? id,
    String? row,
    int? number,
    SeatStatus? status,
  }) {
    return Seat(
      id: id ?? this.id,
      row: row ?? this.row,
      number: number ?? this.number,
      status: status ?? this.status,
    );
  }
}

class SeatLayout {
  static const int rows = 8;
  static const int seatsPerRow = 8;
  static const List<String> rowLabels = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H'];

  static List<List<Seat>> generateSeats({List<String> bookedSeats = const []}) {
    return List.generate(rows, (rowIndex) {
      return List.generate(seatsPerRow, (colIndex) {
        final seatId = '${rowLabels[rowIndex]}${colIndex + 1}';
        final isBooked = bookedSeats.contains(seatId);

        return Seat(
          id: seatId,
          row: rowLabels[rowIndex],
          number: colIndex + 1,
          status: isBooked ? SeatStatus.occupied : SeatStatus.available,
        );
      });
    });
  }

  static List<Seat> flattenSeats(List<List<Seat>> seatGrid) {
    return seatGrid.expand((row) => row).toList();
  }

  static List<Seat> getSelectedSeats(List<List<Seat>> seatGrid) {
    return flattenSeats(seatGrid)
        .where((seat) => seat.isSelected)
        .toList();
  }

  static int countSelectedSeats(List<List<Seat>> seatGrid) {
    return getSelectedSeats(seatGrid).length;
  }

  static List<String> getSelectedSeatIds(List<List<Seat>> seatGrid) {
    return getSelectedSeats(seatGrid)
        .map((seat) => seat.id)
        .toList();
  }

  static void clearSelection(List<List<Seat>> seatGrid) {
    for (var row in seatGrid) {
      for (var seat in row) {
        if (seat.isSelected) {
          seat.status = SeatStatus.available;
        }
      }
    }
  }
}