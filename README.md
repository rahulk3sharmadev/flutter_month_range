# flutter_month_range

A simple, elegant **horizontal month-based range picker** for Flutter — designed for single month view selection with smooth navigation.

## Features

✅ Single month view  
✅ Smooth horizontal navigation with arrows  
✅ Range highlight between start and end date  
✅ Easy integration with `showDialog`  
✅ Lightweight, no dependencies except `intl`  

## Installation

Add to your `pubspec.yaml`:

```yaml
dependencies:
  flutter_month_range: ^0.0.5
```

## 📸 Screenshot

![Screenshot](https://raw.githubusercontent.com/rahulk3sharmadev/flutter_month_range/main/screenshots/demo_1.png)
![Screenshot](https://raw.githubusercontent.com/rahulk3sharmadev/flutter_month_range/main/screenshots/demo_2.png)

## Usage

```dart
FloatingActionButton(
  onPressed: () async {
    DateTimeRange? result = await showDialog<DateTimeRange>(
      context: context,
      builder: (context) => CustomDateRangePicker(
        firstDate: DateTime(2022, 1, 1),
        lastDate: DateTime(2030, 12, 31),
        startDateLabel: 'Start Date',
        endDateLabel: 'End Date',
        dateFormat: 'dd-MM-yyyy',
        monthYearFormat: 'MMM yyyy',
        disablePastDates: false,
        // applyButtonText: 'Done',
        // applyButtonHeight: 46,
        // applyButtonBackgroundColor: Colors.blue,
        // Optional styling parameters:
        // applyButtonTextColor: Colors.white,
        // rangeColor: Colors.blue.shade300,
        // selectedDateColor: Colors.blue.shade700,
        // selectedDateBorderColor: Colors.white,
        customApplyButton: Container(
          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 32),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.teal, Colors.purple],
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Center(
            child: Text(
              'Book Now',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
      ),
    );

    if (result != null) {
      print('Selected: ${result.start} to ${result.end}');
    }
  },
  child: const Icon(Icons.calendar_month_outlined),
)
```

## Features
- Select range in a single-month horizontal view
- Smooth animation between months
- Customizable colors

## License

MIT License © Rahul Sharma
