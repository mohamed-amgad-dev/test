import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(const NamePickerApp());
}

// Root widget configuring the Material 3 theme and starting screen.
class NamePickerApp extends StatelessWidget {
  const NamePickerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Name Picker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4338CA), // Indigo / Deep Purple palette
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      home: const NamePickerHome(),
    );
  }
}

// Main screen holding the name list, text input, and random selection state.
class NamePickerHome extends StatefulWidget {
  const NamePickerHome({super.key});

  @override
  State<NamePickerHome> createState() => _NamePickerHomeState();
}

class _NamePickerHomeState extends State<NamePickerHome> {
  // Controller to read and clear the TextField input.
  final TextEditingController _nameController = TextEditingController();

  // List storing all names added by the user.
  final List<String> _names = [];

  // Dart Random instance used to pick a random index from _names.
  final Random _random = Random();

  // Holds the currently chosen winner name (null before picking).
  String? _pickedName;

  @override
  void dispose() {
    // Always dispose TextEditingController to prevent memory leaks.
    _nameController.dispose();
    super.dispose();
  }

  // Helper method to display a single floating SnackBar message.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Validates and adds a new name to the list.
  void _addName() {
    final String trimmed = _nameController.text.trim();
    if (trimmed.isEmpty) {
      _showMessage('Please enter a name first.');
      return;
    }

    setState(() {
      _names.add(trimmed);
      _nameController.clear();
    });
  }

  // Removes one name by its index and clears the winner if no longer present.
  void _removeName(int index) {
    setState(() {
      _names.removeAt(index);
      if (_names.isEmpty || (_pickedName != null && !_names.contains(_pickedName))) {
        _pickedName = null;
      }
    });
  }

  // Picks a random name from _names using Dart's Random class.
  void _pickRandomName() {
    if (_names.isEmpty) {
      _showMessage('Please add at least one name first.');
      return;
    }

    final int randomIndex = _random.nextInt(_names.length);
    setState(() {
      _pickedName = _names[randomIndex];
    });
  }

  // Resets the entire list and clears the picked name.
  void _clearAll() {
    if (_names.isEmpty) return;

    setState(() {
      _names.clear();
      _pickedName = null;
    });
    _showMessage('All names cleared.');
  }

  // Top highlighted Card displaying either the chosen name or a helpful prompt.
  Widget _buildResultCard(ColorScheme colors) {
    final bool hasWinner = _pickedName != null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(
          gradient: hasWinner
              ? const LinearGradient(
                  colors: [Color(0xFF4338CA), Color(0xFF6D28D9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: hasWinner ? null : colors.primaryContainer.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(16),
          border: hasWinner
              ? null
              : Border.all(color: colors.primary.withValues(alpha: 0.18)),
        ),
        child: Column(
          children: [
            Icon(
              hasWinner ? Icons.emoji_events_rounded : Icons.casino_outlined,
              size: 36,
              color: hasWinner ? const Color(0xFFFDE047) : colors.primary,
            ),
            const SizedBox(height: 8),
            Text(
              hasWinner ? 'Selected Name' : 'Ready to Pick',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
                color: hasWinner
                    ? Colors.white.withValues(alpha: 0.9)
                    : colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hasWinner
                  ? _pickedName!
                  : 'Tap "Pick a Random Name" to choose a winner',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: hasWinner ? 26 : 15,
                fontWeight: hasWinner ? FontWeight.bold : FontWeight.w500,
                color: hasWinner ? Colors.white : colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Input row containing the TextField and "Add" button.
  Widget _buildInputRow(ColorScheme colors) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _nameController,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _addName(),
            decoration: InputDecoration(
              labelText: 'Enter a name',
              hintText: 'e.g. Ali, Sara, Omar',
              filled: true,
              fillColor: Colors.white,
              prefixIcon: Icon(Icons.person_add_alt_1_outlined, color: colors.primary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: colors.outlineVariant),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            onPressed: _addName,
            icon: const Icon(Icons.add),
            label: const Text('Add'),
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Scrollable list of added names, or an empty state message when empty.
  Widget _buildNamesList(ColorScheme colors) {
    if (_names.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.group_add_outlined,
                size: 52,
                color: colors.primary.withValues(alpha: 0.45),
              ),
              const SizedBox(height: 12),
              Text(
                'No names yet. Add names above to start.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: _names.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final String name = _names[index];
        final bool isWinner = name == _pickedName;

        return Card(
          color: isWinner
              ? colors.primaryContainer.withValues(alpha: 0.6)
              : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: isWinner ? colors.primary : colors.outlineVariant.withValues(alpha: 0.6),
              width: isWinner ? 1.5 : 1,
            ),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isWinner ? colors.primary : colors.primaryContainer,
              foregroundColor: isWinner ? Colors.white : colors.onPrimaryContainer,
              child: Text(
                '${index + 1}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            title: Text(
              name,
              style: TextStyle(
                fontWeight: isWinner ? FontWeight.bold : FontWeight.w500,
              ),
            ),
            trailing: IconButton(
              icon: Icon(Icons.delete_outline, color: colors.error),
              tooltip: 'Remove name',
              onPressed: () => _removeName(index),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Name Picker',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        backgroundColor: colors.primary,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Highlighted result card at the top.
                _buildResultCard(colors),
                const SizedBox(height: 16),

                // 2. Name input TextField and Add button.
                _buildInputRow(colors),
                const SizedBox(height: 16),

                // 3. List header with count and Clear All button.
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Names (${_names.length})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _names.isEmpty ? null : _clearAll,
                      icon: const Icon(Icons.delete_sweep_outlined, size: 20),
                      label: const Text('Clear All'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // 4. Scrollable list of names.
                Expanded(
                  child: _buildNamesList(colors),
                ),
                const SizedBox(height: 14),

                // 5. Prominent button to pick a random name.
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton.icon(
                    onPressed: _pickRandomName,
                    icon: const Icon(Icons.shuffle_rounded),
                    label: const Text(
                      'Pick a Random Name',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
