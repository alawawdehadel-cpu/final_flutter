import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/common.dart';

// The app settings. Every change is saved right away.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> clearData(BuildContext context) async {
    bool yes = await confirmDelete(
      context,
      'Clear local data?',
      'This deletes all saved trips, expenses and favorites. It cannot be undone.',
    );
    if (yes) {
      await appState.clearData();
      if (context.mounted) {
        showMessage(context, 'Local data cleared.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Dark mode'),
                secondary: const Icon(Icons.dark_mode_outlined),
                value: appState.darkMode,
                onChanged: (value) {
                  appState.darkMode = value;
                  appState.save();
                },
              ),
              SwitchListTile(
                title: const Text('Use Fahrenheit (°F)'),
                secondary: const Icon(Icons.thermostat_outlined),
                value: appState.fahrenheit,
                onChanged: (value) {
                  appState.fahrenheit = value;
                  appState.save();
                },
              ),
              ListTile(
                leading: const Icon(Icons.payments_outlined),
                title: const Text('Currency'),
                trailing: DropdownButton<String>(
                  value: appState.currency,
                  items: const [
                    DropdownMenuItem(value: 'JOD', child: Text('JOD 25')),
                    DropdownMenuItem(value: 'JD', child: Text('25 JD')),
                    DropdownMenuItem(value: 'د.أ', child: Text('25 د.أ')),
                  ],
                  onChanged: (value) {
                    appState.currency = value!;
                    appState.save();
                  },
                ),
              ),

              const SectionTitle(title: 'Default travel preferences'),
              const Text('These are selected when you create a new trip.', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (String p in travelPreferences)
                    FilterChip(
                      label: Text(p),
                      selected: appState.defaultPreferences.contains(p),
                      onSelected: (selected) {
                        if (selected) {
                          appState.defaultPreferences.add(p);
                        } else {
                          appState.defaultPreferences.remove(p);
                        }
                        appState.save();
                      },
                    ),
                ],
              ),

              const SectionTitle(title: 'Data'),
              ListTile(
                leading: const Icon(Icons.delete_sweep_outlined, color: AppColors.red),
                title: const Text('Clear local data', style: TextStyle(color: AppColors.red)),
                subtitle: const Text('Trips, expenses and favorites'),
                onTap: () => clearData(context),
              ),

              const SectionTitle(title: 'About'),
              const Text(
                'TripMate 1.0.0\n'
                'Weather comes from the free Open-Meteo API. '
                'Recommendations are simple rules, not AI. '
                'All data stays on your phone.',
              ),
              TextButton(
                onPressed: () => showAboutTripMate(context),
                child: const Text('About & licenses'),
              ),
            ],
          );
        },
      ),
    );
  }
}
