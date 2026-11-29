
import 'package:flutter/material.dart';

void main() {
  runApp(const ParkingFeeApp());
}

class ParkingFeeApp extends StatelessWidget {
  const ParkingFeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Parking Fee Estimator',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),
      ),
      home: const ParkingHomePage(),
    );
  }
}

class ParkingHomePage extends StatefulWidget {
  const ParkingHomePage({super.key});

  @override
  State<ParkingHomePage> createState() =>
      _ParkingHomePageState();
}

class _ParkingHomePageState
    extends State<ParkingHomePage> {

  TimeOfDay? arrivalTime;
  TimeOfDay? departureTime;

  final TextEditingController rateController =
      TextEditingController();

  double? totalFee;
  int? totalMinutes;

  String? errorMessage;

  @override
  void dispose() {
    rateController.dispose();
    super.dispose();
  }

  // Select arrival or departure time
  Future<void> selectTime(bool isArrival) async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: isArrival
          ? (arrivalTime ?? TimeOfDay.now())
          : (departureTime ?? TimeOfDay.now()),
    );

    if (selectedTime != null) {
      setState(() {
        if (isArrival) {
          arrivalTime = selectedTime;
        } else {
          departureTime = selectedTime;
        }

        totalFee = null;
        totalMinutes = null;
        errorMessage = null;
      });
    }
  }

  // Convert TimeOfDay to minutes
  int convertToMinutes(TimeOfDay time) {
    return time.hour * 60 + time.minute;
  }

  // Calculate parking fee
  void calculateFee() {
    setState(() {
      totalFee = null;
      totalMinutes = null;
      errorMessage = null;
    });

    if (arrivalTime == null || departureTime == null) {
      setState(() {
        errorMessage = 'Please select arrival and departure times.';
      });
      return;
    }

    final rate = double.tryParse(rateController.text.trim());

    if (rate == null || rate <= 0) {
      setState(() {
        errorMessage = 'Please enter a valid hourly rate greater than zero.';
      });
      return;
    }

    int arrival = convertToMinutes(arrivalTime!);
    int departure = convertToMinutes(departureTime!);

    // If departure is earlier, parking continues the next day
    if (departure < arrival) {
      departure += 24 * 60;
    }

    int duration = departure - arrival;

    if (duration <= 0) {
      setState(() {
        errorMessage = 'Parking duration must be greater than zero.';
      });
      return;
    }

    // Convert minutes into hours
    double hours = duration / 60.0;

    // Calculate total parking fee
    double fee = hours * rate;

    setState(() {
      totalMinutes = duration;
      totalFee = fee;
    });
  }

  // Format duration
  String get formattedDuration {
    if (totalMinutes == null) return '';

    int hours = totalMinutes! ~/ 60;
    int minutes = totalMinutes! % 60;

    if (hours == 0) {
      return '$minutes minutes';
    }

    if (minutes == 0) {
      return '$hours hours';
    }

    return '$hours hours and $minutes minutes';
  }

  // Reset all fields
  void resetForm() {
    setState(() {
      arrivalTime = null;
      departureTime = null;
      rateController.clear();
      totalFee = null;
      totalMinutes = null;
      errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        title: const Text(
          'Parking Fee Estimator',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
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

            const SizedBox(height: 25),

            // Parking details card
            Card(
              elevation: 2,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const Text(
                      'Parking Details',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Arrival Time',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),

                    const SizedBox(height: 8),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => selectTime(true),
                        icon: const Icon(Icons.access_time),
                        label: Text(
                          arrivalTime == null
                              ? 'Select Arrival Time'
                              : arrivalTime!.format(context),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Departure Time',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),

                    const SizedBox(height: 8),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => selectTime(false),
                        icon: const Icon(Icons.access_time),
                        label: Text(
                          departureTime == null
                              ? 'Select Departure Time'
                              : departureTime!.format(context),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Hourly Parking Rate (\$)',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),

                    const SizedBox(height: 8),

                    TextField(
                      controller: rateController,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Enter rate per hour',
                        prefixIcon: const Icon(Icons.attach_money),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (_) {
                        setState(() {
                          totalFee = null;
                          totalMinutes = null;
                          errorMessage = null;
                        });
                      },
                    ),

                    const SizedBox(height: 25),

                    // Calculate button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: calculateFee,
                        icon: const Icon(Icons.calculate),
                        label: const Text(
                          'Calculate Fee',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width: double.infinity,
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

            // Error message
            if (errorMessage != null)
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    errorMessage!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

            // Parking result
            if (totalFee != null)
              Card(
                elevation: 3,
                color: Colors.indigo.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(20),

                  child: Column(
                    children: [

                      const Icon(
                        Icons.receipt_long,
                        color: Colors.indigo,
                        size: 40,
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        'Parking Summary',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const Divider(height: 30),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Parking Duration'),
                          Text(
                            formattedDuration,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        'Total Parking Fee',
                        style: TextStyle(fontSize: 16),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        '\$${totalFee!.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 34,
                          color: Colors.indigo,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      const Text(
                        'Estimated parking cost',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 25),

            const Text(
              'Parking Fee Estimator | Flutter Project',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
