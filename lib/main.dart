
import 'package:flutter/material.dart';

void main() {
  runApp(const ParkingFeeApp());
}

class ParkingFeeApp extends StatelessWidget {
  const ParkingFeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Parking Fee Estimator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F6FA),
      ),
      home: const ParkingHomePage(),
    );
  }
}

// ==========================================
// PAGE 1: PARKING DETAILS
// ==========================================

class ParkingHomePage extends StatefulWidget {
  const ParkingHomePage({super.key});

  @override
  State<ParkingHomePage> createState() =>
      _ParkingHomePageState();
}

class _ParkingHomePageState extends State<ParkingHomePage> {
  TimeOfDay? arrivalTime;
  TimeOfDay? departureTime;

  final TextEditingController rateController =
      TextEditingController(text: '2.00');

  String? errorMessage;

  @override
  void dispose() {
    rateController.dispose();
    super.dispose();
  }

  Future<void> selectTime(bool isArrival) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: isArrival
          ? (arrivalTime ?? TimeOfDay.now())
          : (departureTime ?? TimeOfDay.now()),
    );

    if (selected != null) {
      setState(() {
        if (isArrival) {
          arrivalTime = selected;
        } else {
          departureTime = selected;
        }
        errorMessage = null;
      });
    }
  }

  int convertToMinutes(TimeOfDay time) {
    return time.hour * 60 + time.minute;
  }

  void calculateFee() {
    setState(() {
      errorMessage = null;
    });

    if (arrivalTime == null || departureTime == null) {
      setState(() {
        errorMessage =
            'Please select arrival and departure times.';
      });
      return;
    }

    final rate = double.tryParse(rateController.text.trim());

    if (rate == null || rate <= 0) {
      setState(() {
        errorMessage =
            'Please enter a valid hourly rate greater than zero.';
      });
      return;
    }

    final arrival = convertToMinutes(arrivalTime!);
    var departure = convertToMinutes(departureTime!);

    // Support overnight parking.
    if (departure < arrival) {
      departure += 24 * 60;
    }

    final duration = departure - arrival;

    if (duration <= 0) {
      setState(() {
        errorMessage =
            'Parking duration must be greater than zero.';
      });
      return;
    }

    final hours = duration / 60.0;
    final totalFee = hours * rate;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ParkingSummaryPage(
          arrivalTime: arrivalTime!,
          departureTime: departureTime!,
          duration: duration,
          hourlyRate: rate,
          totalFee: totalFee,
          onNewCalculation: resetForm,
        ),
      ),
    );
  }

  // Reset all fields for a new calculation.
  void resetForm() {
    setState(() {
      arrivalTime = null;
      departureTime = null;
      rateController.text = '2.00';
      errorMessage = null;
    });
  }

  Widget timeField(
    String label,
    TimeOfDay? time,
    bool isArrival,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => selectTime(isArrival),
            icon: const Icon(Icons.access_time),
            label: Text(
              time == null
                  ? 'Select $label'
                  : time.format(context),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                vertical: 17,
              ),
              alignment: Alignment.centerLeft,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Parking Fee Estimator',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.indigo,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),

            const Icon(
              Icons.local_parking,
              size: 65,
              color: Colors.indigo,
            ),

            const SizedBox(height: 10),

            const Text(
              'Calculate Your Parking Cost',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Parking Details',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 22),

                    timeField(
                      'Arrival Time',
                      arrivalTime,
                      true,
                    ),

                    const SizedBox(height: 20),

                    timeField(
                      'Departure Time',
                      departureTime,
                      false,
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Hourly Parking Rate (\$)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 8),

                    TextField(
                      controller: rateController,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        prefixText: '\$ ',
                        hintText: 'Enter rate per hour',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 20),

                    if (errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: 15,
                        ),
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: calculateFee,
                        icon: const Icon(Icons.calculate),
                        label: const Text('Calculate Fee'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: 17,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Center(
                      child: TextButton.icon(
                        onPressed: resetForm,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reset'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Page 1: Parking Details',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// PAGE 2: PARKING SUMMARY
// ==========================================

class ParkingSummaryPage extends StatelessWidget {
  final TimeOfDay arrivalTime;
  final TimeOfDay departureTime;
  final int duration;
  final double hourlyRate;
  final double totalFee;

  // Callback to reset Page 1.
  final VoidCallback onNewCalculation;

  const ParkingSummaryPage({
    super.key,
    required this.arrivalTime,
    required this.departureTime,
    required this.duration,
    required this.hourlyRate,
    required this.totalFee,
    required this.onNewCalculation,
  });

  String get formattedDuration {
    final hours = duration ~/ 60;
    final minutes = duration % 60;

    if (minutes == 0) {
      return '$hours hours';
    }

    return '$hours hours $minutes minutes';
  }

  Widget summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 15),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Parking Summary',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),

            const Icon(
              Icons.receipt_long,
              size: 75,
              color: Colors.indigo,
            ),

            const SizedBox(height: 15),

            const Text(
              'Parking Summary',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    summaryRow(
                      'Arrival Time',
                      arrivalTime.format(context),
                    ),

                    const Divider(),

                    summaryRow(
                      'Departure Time',
                      departureTime.format(context),
                    ),

                    const Divider(),

                    summaryRow(
                      'Parking Duration',
                      formattedDuration,
                    ),

                    const Divider(),

                    summaryRow(
                      'Hourly Rate',
                      '\$${hourlyRate.toStringAsFixed(2)}',
                    ),

                    const Divider(),

                    const SizedBox(height: 15),

                    const Text(
                      'Total Parking Fee',
                      style: TextStyle(fontSize: 17),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      '\$${totalFee.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Estimated parking cost',
                      style: TextStyle(
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Return to Page 1 without losing entered data.
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.edit),
              label: const Text('Back to Edit Details'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Return to Page 1 and clear all previous data.
            OutlinedButton.icon(
              onPressed: () {
                onNewCalculation();
                Navigator.pop(context);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('New Calculation'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Page 2: Parking Summary',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
