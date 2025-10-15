import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CustomDateRangePicker extends StatefulWidget {
  final DateTime firstDate;
  final DateTime lastDate;
  final DateTimeRange? initialDateRange;

  // Text customization
  final String startDateLabel;
  final String endDateLabel;
  final String dateFormat;
  final String monthYearFormat;

  // Date restrictions
  final bool disablePastDates;
  final bool disableFutureDates;

  // Button customization
  final String applyButtonText;
  final double applyButtonHeight;
  final Color? applyButtonBackgroundColor;
  final Color? applyButtonTextColor;
  final Widget? customApplyButton;

  // Color customization
  final Color rangeColor;
  final Color? selectedDateColor;
  final Color selectedDateBorderColor;

  const CustomDateRangePicker({
    Key? key,
    required this.firstDate,
    required this.lastDate,
    this.initialDateRange,
    this.startDateLabel = 'Start Date',
    this.endDateLabel = 'End Date',
    this.dateFormat = 'dd MMM yyyy',
    this.monthYearFormat = 'MMMM yyyy',
    this.disablePastDates = false,
    this.disableFutureDates = false,
    this.applyButtonText = 'Apply',
    this.applyButtonHeight = 46,
    this.applyButtonBackgroundColor,
    this.applyButtonTextColor,
    this.customApplyButton,
    this.rangeColor = const Color(0xFF4DB6AC), // Colors.teal.shade300
    this.selectedDateColor,
    this.selectedDateBorderColor = Colors.white,
  }) : super(key: key);

  @override
  State<CustomDateRangePicker> createState() => _CustomDateRangePickerState();
}

class _CustomDateRangePickerState extends State<CustomDateRangePicker> {
  late DateTime _currentMonth;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime.now();
    _startDate = widget.initialDateRange?.start;
    _endDate = widget.initialDateRange?.end;
  }

  void _previousMonth() {
    // Prevent going to past months if past dates are disabled
    if (widget.disablePastDates) {
      final now = DateTime.now();
      final previousMonth = DateTime(
        _currentMonth.year,
        _currentMonth.month - 1,
      );
      // Check if the previous month is entirely in the past
      final lastDayOfPreviousMonth = DateTime(
        previousMonth.year,
        previousMonth.month + 1,
        0,
      );
      final today = DateTime(now.year, now.month, now.day);

      if (lastDayOfPreviousMonth.isBefore(today)) {
        return; // Don't allow navigation to past months
      }
    }

    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
    });
  }

  void _nextMonth() {
    // Prevent going to future months if future dates are disabled
    if (widget.disableFutureDates) {
      final now = DateTime.now();
      final nextMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
      // Check if the next month is entirely in the future
      final firstDayOfNextMonth = DateTime(nextMonth.year, nextMonth.month, 1);
      final today = DateTime(now.year, now.month, now.day);

      if (firstDayOfNextMonth.isAfter(today)) {
        return; // Don't allow navigation to future months
      }
    }

    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
    });
  }

  bool _isDateDisabled(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final checkDate = DateTime(date.year, date.month, date.day);

    if (widget.disablePastDates && checkDate.isBefore(today)) {
      return true;
    }

    if (widget.disableFutureDates && checkDate.isAfter(today)) {
      return true;
    }

    return false;
  }

  void _onDateSelected(DateTime date) {
    if (_isDateDisabled(date)) {
      return;
    }

    setState(() {
      if (_startDate == null || (_startDate != null && _endDate != null)) {
        _startDate = date;
        _endDate = null;
      } else if (date.isBefore(_startDate!)) {
        _startDate = date;
      } else {
        _endDate = date;
      }
    });
  }

  bool _isInRange(DateTime date) {
    if (_startDate == null || _endDate == null) return false;
    return date.isAfter(_startDate!.subtract(const Duration(days: 1))) &&
        date.isBefore(_endDate!.add(const Duration(days: 1)));
  }


  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  List<DateTime> _getDaysInMonth() {
    final firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final lastDay = DateTime(_currentMonth.year, _currentMonth.month + 1, 0);
    final days = <DateTime>[];

    // Add empty days for proper alignment (previous month dates)
    final firstWeekday = firstDay.weekday % 7;
    for (int i = 0; i < firstWeekday; i++) {
      days.add(firstDay.subtract(Duration(days: firstWeekday - i)));
    }

    // Add all days in current month
    for (int i = 0; i < lastDay.day; i++) {
      days.add(DateTime(_currentMonth.year, _currentMonth.month, i + 1));
    }

    // Add days from next month to fill the last row (if needed)
    final remainingDays = 42 - days.length; // 6 rows * 7 days = 42 total cells
    for (int i = 1; i <= remainingDays; i++) {
      days.add(DateTime(_currentMonth.year, _currentMonth.month + 1, i));
    }

    return days;
  }

  @override
  Widget build(BuildContext context) {
    final primary = widget.rangeColor;
    final selectedColor = widget.selectedDateColor ?? widget.rangeColor;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Start and End Date Display
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(0),
                      border: Border(
                        right: BorderSide(
                          color: Colors.grey.shade400,
                          width: 1,
                        ),
                        bottom: BorderSide(
                          color: Colors.grey.shade400,
                          width: 1,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          widget.startDateLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _startDate != null
                              ? DateFormat(
                            widget.dateFormat,
                          ).format(_startDate!)
                              : 'Select',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(0),
                      border: Border(
                        bottom: BorderSide(
                          color: Colors.grey.shade400,
                          width: 1,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          widget.endDateLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _endDate != null
                              ? DateFormat(widget.dateFormat).format(_endDate!)
                              : 'Select',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Month Navigation
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () {
                    // Check if we can go to previous month
                    if (widget.disablePastDates) {
                      final now = DateTime.now();
                      final previousMonth = DateTime(
                        _currentMonth.year,
                        _currentMonth.month - 1,
                      );
                      final lastDayOfPreviousMonth = DateTime(
                        previousMonth.year,
                        previousMonth.month + 1,
                        0,
                      );
                      final today = DateTime(now.year, now.month, now.day);

                      if (lastDayOfPreviousMonth.isBefore(today)) {
                        return; // Don't allow
                      }
                    }
                    _previousMonth();
                  },
                  child: Opacity(
                    opacity:
                    widget.disablePastDates &&
                        DateTime(
                          _currentMonth.year,
                          _currentMonth.month,
                          1,
                        ).isBefore(
                          DateTime(
                            DateTime.now().year,
                            DateTime.now().month,
                            DateTime.now().day,
                          ),
                        )
                        ? 0.3
                        : 1.0,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.black87),
                      ),
                      child: const Icon(
                        Icons.chevron_left,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
                Text(
                  DateFormat(widget.monthYearFormat).format(_currentMonth),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                InkWell(
                  onTap: () {
                    // Check if we can go to next month
                    if (widget.disableFutureDates) {
                      final now = DateTime.now();
                      final nextMonth = DateTime(
                        _currentMonth.year,
                        _currentMonth.month + 1,
                      );
                      final firstDayOfNextMonth = DateTime(
                        nextMonth.year,
                        nextMonth.month,
                        1,
                      );
                      final today = DateTime(now.year, now.month, now.day);

                      if (firstDayOfNextMonth.isAfter(today)) {
                        return; // Don't allow
                      }
                    }
                    _nextMonth();
                  },
                  child: Opacity(
                    opacity:
                    widget.disableFutureDates &&
                        DateTime(
                          _currentMonth.year,
                          _currentMonth.month + 1,
                          1,
                        ).isAfter(
                          DateTime(
                            DateTime.now().year,
                            DateTime.now().month,
                            DateTime.now().day,
                          ),
                        )
                        ? 0.3
                        : 1.0,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.black87),
                      ),
                      child: const Icon(
                        Icons.chevron_right,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Weekday Headers
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                  .map(
                    (day) => SizedBox(
                  width: 40,
                  child: Center(
                    child: Text(
                      day,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ),
              )
                  .toList(),
            ),
            const SizedBox(height: 18),

            // Calendar Grid
            GridView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1,
              ),
              itemCount: _getDaysInMonth().length,
              itemBuilder: (context, index) {
                final date = _getDaysInMonth()[index];
                final isCurrentMonth = date.month == _currentMonth.month;
                final isInRange = _isInRange(date);
                final isStartDate =
                    _startDate != null && _isSameDay(date, _startDate!);
                final isEndDate =
                    _endDate != null && _isSameDay(date, _endDate!);
                final isStartOrEnd = isStartDate || isEndDate;
                final isDisabled = _isDateDisabled(date);

                // Check if it's the first (Sunday) or last (Saturday) day of the week
                final weekday = date.weekday % 7; // 0 = Sunday, 6 = Saturday
                final isWeekStart = weekday == 0;
                final isWeekEnd = weekday == 6;
                double radius = 20;

                BorderRadius? borderRadius;
                if (isStartDate && isEndDate) {
                  // Single day selection
                  borderRadius = BorderRadius.circular(radius);
                } else if (isStartDate) {
                  borderRadius = const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    bottomLeft: Radius.circular(20),
                    topRight: Radius.circular(0),
                    bottomRight: Radius.circular(0),
                  );
                } else if (isEndDate) {
                  borderRadius = BorderRadius.only(
                    topLeft: Radius.circular(0),
                    bottomLeft: Radius.circular(0),
                    topRight: Radius.circular(radius),
                    bottomRight: Radius.circular(radius),
                  );
                } else if (isInRange) {
                  if (isWeekStart) {
                    borderRadius = BorderRadius.only(
                      topLeft: Radius.circular(radius),
                      bottomLeft: Radius.circular(radius),
                    );
                  } else if (isWeekEnd) {
                    borderRadius = BorderRadius.only(
                      topRight: Radius.circular(radius),
                      bottomRight: Radius.circular(radius),
                    );
                  } else {
                    borderRadius = BorderRadius.zero;
                  }
                }

                return GestureDetector(
                  onTap: isCurrentMonth && !isDisabled
                      ? () => _onDateSelected(date)
                      : null,
                  child: Stack(
                    alignment: (isStartDate && isEndDate)
                        ? Alignment.center
                        : isEndDate
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: isStartOrEnd
                              ? Colors.transparent
                              : isInRange
                              ? primary
                              : Colors.transparent,
                          borderRadius:
                          borderRadius ?? BorderRadius.circular(0),
                        ),
                        child: Center(
                          child: Text(
                            '${date.day}',
                            style: TextStyle(
                              color: !isCurrentMonth
                                  ? Colors.grey.shade400
                                  : isDisabled
                                  ? Colors.grey.shade400
                                  : isInRange
                                  ? Colors.white
                                  : Colors.black,
                              fontWeight: isStartOrEnd
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                      isStartOrEnd
                          ? Container(
                        width: 35,
                        height: 34,
                        alignment: Alignment.centerRight,
                        decoration: BoxDecoration(
                          color: selectedColor,
                          border: Border(),
                          borderRadius: (isStartDate && isEndDate)
                              ? BorderRadius.circular(20)
                              : (isStartDate && _endDate == null)
                              ? BorderRadius.circular(20)
                              : BorderRadius.only(
                            topLeft: Radius.circular(
                              isEndDate ? 0 : 20,
                            ),
                            bottomLeft: Radius.circular(
                              isEndDate ? 0 : 20,
                            ),
                            topRight: Radius.circular(
                              isEndDate ? 20 : 0,
                            ),
                            bottomRight: Radius.circular(
                              isEndDate ? 20 : 0,
                            ),
                          ),
                        ),
                        child: Container(
                          width: 35,
                          height: 34,
                          alignment: Alignment.centerRight,
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            border: Border.all(
                              color: widget.selectedDateBorderColor,
                              width: 3,
                            ),
                            borderRadius: BorderRadius.circular(radius),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                spreadRadius: 1,
                                blurRadius: 1,
                                offset: Offset(1, 1),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              '${date.day}',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      )
                          : SizedBox(),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            const SizedBox(height: 20),

            // Submit Button
            widget.customApplyButton != null
                ? GestureDetector(
              onTap: _startDate != null && _endDate != null
                  ? () {
                Navigator.of(context).pop(
                  DateTimeRange(start: _startDate!, end: _endDate!),
                );
              }
                  : null,
              child: widget.customApplyButton,
            )
                : SizedBox(
              width: 380,
              height: widget.applyButtonHeight,
              child: ElevatedButton(
                onPressed: _startDate != null && _endDate != null
                    ? () {
                  Navigator.of(context).pop(
                    DateTimeRange(
                      start: _startDate!,
                      end: _endDate!,
                    ),
                  );
                }
                    : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  backgroundColor:
                  widget.applyButtonBackgroundColor ?? primary,
                  disabledBackgroundColor: Colors.grey.shade300,
                ),
                child: Text(
                  widget.applyButtonText,
                  style: TextStyle(
                    fontSize: 16,
                    color: widget.applyButtonTextColor ?? Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
