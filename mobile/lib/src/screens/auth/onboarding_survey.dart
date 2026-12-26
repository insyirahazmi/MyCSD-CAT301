import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../theme/app_theme.dart';
import 'signup.dart' show AuthFeedbackType, showAuthFeedback;

class OnboardingSurveyPage extends StatefulWidget {
  const OnboardingSurveyPage({
    super.key,
    this.isEditing = false,
  });

  final bool isEditing;

  @override
  State<OnboardingSurveyPage> createState() =>
      _OnboardingSurveyPageState();
}

class _OnboardingSurveyPageState
    extends State<OnboardingSurveyPage> {
  final supabase = Supabase.instance.client;

  String selectedBudget = '';

  final Map<String, double> budgetOptions = {
    'Free events only': 0.0,
    'Up to RM 5': 5.0,
    'Up to RM 10': 10.0,
    'Up to RM 15': 15.0,
    'Up to RM 25': 25.0,
    'Up to RM 50': 50.0,
  };

  bool isLoading = true;
  bool isSaving = false;
  String? loadError;
  String? editNotice;
  late final String? accountId;

  // Options retrieved from Supabase
  List<Map<String, dynamic>> organisers = [];
  List<Map<String, dynamic>> activities = [];
  List<Map<String, dynamic>> cores = [];
  List<Map<String, dynamic>> levels = [];
  List<Map<String, dynamic>> times = [];

  // Selected preferences
  final Set<String> selectedOrganisers = {};
  final Set<int> selectedActivities = {};
  final Set<int> selectedCores = {};
  final Set<int> selectedLevels = {};
  final Set<int> selectedTimes = {};

  String selectedDay = 'Any day';
  String selectedMode = 'No preference';

  @override
  void initState() {
    super.initState();
    accountId = supabase.auth.currentUser?.id;
    loadOptions();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // ==========================================
  // RETRIEVE OPTIONS FROM SUPABASE
  // ==========================================

  Future<void> loadOptions() async {
    setState(() {
      isLoading = true;
      loadError = null;
      editNotice = null;
    });

    try {
      if (accountId == null ||
          supabase.auth.currentUser?.id != accountId) {
        throw StateError('Please sign in again.');
      }

      final orgaData = await supabase
          .rpc('get_verified_organisers');

      final activityData = await supabase
          .from('activity')
          .select('activity_id, activity_name')
          .order('activity_id');

      final coreData = await supabase
          .from('core')
          .select('core_id, core_name')
          .order('core_id');

      final levelData = await supabase
          .from('level')
          .select('level_id, level_name')
          .order('level_id');

      final timeData = await supabase
          .from('time')
          .select('time_id, time_name')
          .order('time_id');

      if (!mounted) return;

      setState(() {
        organisers =
            List<Map<String, dynamic>>.from(orgaData);

        activities =
            List<Map<String, dynamic>>.from(activityData);

        cores =
            List<Map<String, dynamic>>.from(coreData);

        levels =
            List<Map<String, dynamic>>.from(levelData);

        times =
            List<Map<String, dynamic>>.from(timeData);
      });

      if (widget.isEditing) {
        await loadSavedPreferences();
      }
    } catch (e) {
      debugPrint('Load survey error: $e');

      if (mounted) {
        setState(() {
          loadError = 'Unable to load survey options.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Retrieve selected IDs belonging to the student's existing survey.
  Future<Set<T>> getSavedChoices<T extends Object>(
    String table,
    String column,
    int surveyId,
  ) async {
    final rows = await supabase
        .from(table)
        .select(column)
        .eq('survey_id', surveyId);

    return rows.map((row) => row[column] as T).toSet();
  }

  // Preselect the student's existing preferences in edit mode.
  Future<void> loadSavedPreferences() async {
    final saved = await supabase
        .from('user_preferences')
        .select('survey_id, budget, day, mode')
        .eq('user_id', accountId!)
        .maybeSingle();

    if (saved == null) return;

    final surveyId = saved['survey_id'] as int;

    final oldOrganisers = await getSavedChoices<String>(
      'preferred_orga', 'orga_id', surveyId,
    );
    final oldActivities = await getSavedChoices<int>(
      'preferred_activity', 'activity_id', surveyId,
    );
    final oldCores = await getSavedChoices<int>(
      'preferred_core', 'core_id', surveyId,
    );
    final oldLevels = await getSavedChoices<int>(
      'preferred_level', 'level_id', surveyId,
    );
    final oldTimes = await getSavedChoices<int>(
      'preferred_time', 'time_id', surveyId,
    );

    // Keep only options still available in the survey.
    // In particular, an organiser may no longer be verified.
    final oldCount = oldOrganisers.length + oldActivities.length +
        oldCores.length + oldLevels.length + oldTimes.length;

    oldOrganisers.retainAll(organisers.map((row) => row['orga_id'] as String));
    oldActivities.retainAll(activities.map((row) => row['activity_id'] as int));
    oldCores.retainAll(cores.map((row) => row['core_id'] as int));
    oldLevels.retainAll(levels.map((row) => row['level_id'] as int));
    oldTimes.retainAll(times.map((row) => row['time_id'] as int));

    final availableCount = oldOrganisers.length + oldActivities.length +
        oldCores.length + oldLevels.length + oldTimes.length;

    final oldBudget = double.tryParse(saved['budget']?.toString() ?? '');
    var budgetLabel = '';

    for (final option in budgetOptions.entries) {
      if (option.value == oldBudget) {
        budgetLabel = option.key;
        break;
      }
    }

    if (!mounted) return;

    setState(() {
      selectedOrganisers
        ..clear()
        ..addAll(oldOrganisers);
      selectedActivities
        ..clear()
        ..addAll(oldActivities);
      selectedCores
        ..clear()
        ..addAll(oldCores);
      selectedLevels
        ..clear()
        ..addAll(oldLevels);
      selectedTimes
        ..clear()
        ..addAll(oldTimes);

      selectedDay = saved['day'].toString();
      selectedMode = saved['mode'].toString();
      selectedBudget = budgetLabel;

      if (oldCount != availableCount) {
        editNotice = 'Some previously saved options are no longer available. '
            'Please review your choices before saving.';
      }
    });
  }

  // ==========================================
  // SAVE STUDENT PREFERENCES
  // ==========================================

  Future<void> saveSurvey() async {
    if (isSaving) return;

    if (accountId == null ||
        supabase.auth.currentUser?.id != accountId) {
      showMessage('Please log in again.');
      return;
    }

    if (selectedOrganisers.isEmpty ||
        selectedActivities.isEmpty ||
        selectedCores.isEmpty ||
        selectedLevels.isEmpty ||
        selectedTimes.isEmpty) {
      showMessage(
        'Please select at least one option '
        'in every preference category.',
      );
      return;
    }

    if (selectedOrganisers.length > 5 ||
        selectedActivities.length > 5 ||
        selectedCores.length > 5) {
      showMessage('Please select at most five organisers, activities and cores.');
      return;
    }

    final budget = budgetOptions[selectedBudget];

    if (budget == null) {
      showMessage('Please select your maximum event budget.');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await supabase.rpc(
        'save_user_preferences',
        params: {
          'p_budget': budget,
          'p_day': selectedDay,
          'p_mode': selectedMode,
          'p_orga_ids': selectedOrganisers.toList(),
          'p_activity_ids': selectedActivities.toList(),
          'p_level_ids': selectedLevels.toList(),
          'p_core_ids': selectedCores.toList(),
          'p_time_ids': selectedTimes.toList(),
        },
      );

      if (!mounted) return;

      // Only show success after Supabase has saved the preferences.
      await showAuthFeedback(
        context,
        title: widget.isEditing
            ? 'Preferences updated'
            : 'Survey completed',
        message: widget.isEditing
            ? 'Your event preferences have been updated successfully.'
            : 'Your preferences have been saved successfully. '
                'We will recommend events based on your interests.',
        type: AuthFeedbackType.success,
        buttonText: widget.isEditing ? 'Done' : 'Continue',
      );

      if (!mounted) return;

      // Return success to the login page or student profile.
      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Save survey error: $e');

      showMessage(
        'Unable to save preferences. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // ==========================================
  // UI DESIGN
  // ==========================================

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(28, 20, 28, 30),
      decoration: const BoxDecoration(
        color: AppColors.green,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(40),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: isSaving
                ? null
                : () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.white,
            ),
          ),

          const SizedBox(height: 12),

          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.yellow,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 30,
              color: AppColors.green,
            ),
          ),

          const SizedBox(height: 18),

          Text(
            widget.isEditing
                ? 'Edit event\npreferences'
                : 'Make it\nyour campus',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),

          const SizedBox(height: 14),

          Text(
            widget.isEditing
                ? 'Review and update the event preferences you saved earlier.'
                : 'Tell us what you enjoy so we can '
                  'recommend events that match your interests.',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // Reusable multiple-choice question
  Widget buildChoices<T extends Object>({
    required String title,
    required String description,
    required List<Map<String, dynamic>> options,
    required String idColumn,
    required String nameColumn,
    required Set<T> selected,
    int? maxSelections,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          description,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 13,
          ),
        ),

        const SizedBox(height: 12),

        if (options.isEmpty)
          const Text(
            'No options available yet.',
            style: TextStyle(color: AppColors.muted),
          ),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final id = option[idColumn] as T;
            final name = option[nameColumn].toString();

            final isSelected = selected.contains(id);

            return FilterChip(
              label: Text(name),
              selected: isSelected,
              selectedColor: AppColors.green,
              backgroundColor: AppColors.greenTint,
              checkmarkColor: AppColors.white,
              labelStyle: TextStyle(
                color: isSelected
                    ? AppColors.white
                    : AppColors.ink,
              ),
              onSelected: isSaving
                  ? null
                  : (value) {
                      if (value &&
                          maxSelections != null &&
                          selected.length >= maxSelections) {
                        showMessage(
                          'You can select up to '
                          '$maxSelections options.',
                        );
                        return;
                      }

                      setState(() {
                        if (value) {
                          selected.add(id);
                        } else {
                          selected.remove(id);
                        }
                      });
                    },
            );
          }).toList(),
        ),

        const SizedBox(height: 8),

        Text(
          maxSelections == null
              ? '${selected.length} selected'
              : '${selected.length}/$maxSelections selected',
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 12,
          ),
        ),

        const SizedBox(height: 28),
      ],
    );
  }

  // Reusable single-choice question
  Widget buildSingleChoice({
    required String title,
    required List<String> options,
    required String selectedValue,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),

        const SizedBox(height: 12),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = selectedValue == option;

            return ChoiceChip(
              label: Text(option),
              selected: isSelected,
              selectedColor: AppColors.green,
              backgroundColor: AppColors.greenTint,
              checkmarkColor: AppColors.white,
              labelStyle: TextStyle(
                color: isSelected
                    ? AppColors.white
                    : AppColors.ink,
              ),
              onSelected: isSaving
                  ? null
                  : (value) {
                      if (value) onChanged(option);
                    },
            );
          }).toList(),
        ),

        const SizedBox(height: 28),
      ],
    );
  }

  // ==========================================
  // SURVEY QUESTIONS
  // ==========================================

  Widget buildSurvey() {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (editNotice != null) ...[
            Text(
              editNotice!,
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 18),
          ],

          buildChoices<String>(
            title: '1. Interested clubs and societies',
            description: 'Select 1 to 5 organisers.',
            options: organisers,
            idColumn: 'orga_id',
            nameColumn: 'orga_name',
            selected: selectedOrganisers,
            maxSelections: 5,
          ),

          buildChoices<int>(
            title: '2. Preferred activities',
            description: 'Select 1 to 5 activity types.',
            options: activities,
            idColumn: 'activity_id',
            nameColumn: 'activity_name',
            selected: selectedActivities,
            maxSelections: 5,
          ),

          buildChoices<int>(
            title: '3. Preferred MyCSD cores',
            description: 'Select 1 to 5 MyCSD cores.',
            options: cores,
            idColumn: 'core_id',
            nameColumn: 'core_name',
            selected: selectedCores,
            maxSelections: 5,
          ),

          buildChoices<int>(
            title: '4. Preferred event levels',
            description: 'Select at least one level.',
            options: levels,
            idColumn: 'level_id',
            nameColumn: 'level_name',
            selected: selectedLevels,
          ),

          buildChoices<int>(
            title: '5. Preferred time',
            description: 'Select at least one time slot.',
            options: times,
            idColumn: 'time_id',
            nameColumn: 'time_name',
            selected: selectedTimes,
          ),

          buildSingleChoice(
            title: '6. Preferred day',
            options: [
              'Weekdays',
              'Weekends',
              'Any day',
            ],
            selectedValue: selectedDay,
            onChanged: (value) {
              setState(() {
                selectedDay = value;
              });
            },
          ),

          buildSingleChoice(
            title: '7. Preferred event mode',
            options: [
              'Physical',
              'Online',
              'Hybrid',
              'No preference',
            ],
            selectedValue: selectedMode,
            onChanged: (value) {
              setState(() {
                selectedMode = value;
              });
            },
          ),

          buildSingleChoice(
            title: '8. Maximum event budget (RM)',
            options: budgetOptions.keys.toList(),
            selectedValue: selectedBudget,
            onChanged: (value) {
              setState(() {
                selectedBudget = value;
              });
            },
          ),

          FilledButton(
            onPressed: isSaving ? null : saveSurvey,
            child: isSaving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(widget.isEditing
                    ? 'Save preferences'
                    : 'Complete my preferences'),
          ),

          const SizedBox(height: 14),

          if (!widget.isEditing)
            const Text(
            'You can update your preferences later '
            'in your profile settings.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isSaving,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 480,
              ),
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.green,
                      ),
                    )
                  : loadError != null
                      ? Column(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            Text(loadError!),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: loadOptions,
                              child: const Text('Try again'),
                            ),
                          ],
                        )
                      : SingleChildScrollView(
                          child: Column(
                            children: [
                              buildHeader(),
                              buildSurvey(),
                            ],
                          ),
                        ),
            ),
          ),
        ),
      ),
    );
  }
}