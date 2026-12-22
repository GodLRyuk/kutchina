import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sales_pilot_pro/core/network/masters_api.dart';
import 'package:sales_pilot_pro/core/offline/sync_service.dart';
import 'package:sales_pilot_pro/core/services/api_services.dart';
import 'package:sales_pilot_pro/core/widgets/app_widgets.dart';
import 'package:sales_pilot_pro/core/widgets/form_widgets.dart';
import 'package:sales_pilot_pro/core/widgets/management_form.dart';

class CreateTargetScreen extends StatefulWidget {
  const CreateTargetScreen({super.key});

  @override
  State<CreateTargetScreen> createState() => _CreateTargetScreenState();
}

class _CreateTargetScreenState extends State<CreateTargetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usersByCode = <String, TaskUser>{};
  String? _userId;
  bool _loadingUsers = true;
  String? _usersError;
  Future<List<LocationDistributorMapping>>? _mappings;
  late Future<Map<int, String>> _categories;
  int _mappingRevision = 0;
  int? _distributorId;
  int? _retailerId;
  int? _categoryId;
  int? _locationId;
  final _amount = TextEditingController();
  DateTime _fyDate = DateTime.now();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _categories = _loadCategories();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _loadingUsers = true;
      _usersError = null;
    });

    final usersByCode = <String, TaskUser>{};
    try {
      var pageNumber = 1;
      TaskUsersPage page;
      do {
        page = await TaskUsersApi.fetchAssignTasks(
          page: pageNumber++,
          pageSize: 50,
        );
        if (!mounted) return;
        for (final user in page.users) {
          if (user.userId.isNotEmpty) usersByCode[user.userId] = user;
        }
      } while (page.hasMore && page.users.isNotEmpty);

      setState(() => _usersByCode.addAll(usersByCode));
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _usersError = error is ApiException
            ? error.message
            : 'Unable to load users';
      });
    } finally {
      if (mounted) setState(() => _loadingUsers = false);
    }
  }

  void _selectUser(String? userId) {
    final locationId = int.tryParse(_usersByCode[userId]?.locationId ?? '');
    setState(() {
      _userId = userId;
      _locationId = locationId != null && locationId > 0 ? locationId : null;
      _distributorId = null;
      _retailerId = null;
      _mappingRevision++;
      _mappings = _locationId == null
          ? null
          : MastersApi.fetchLocationDistributorMappings(_locationId!);
    });
  }

  Future<Map<int, String>> _loadCategories() async {
    final categories = await MastersApi.fetchCategories();
    return _masterOptions(
      categories.map((category) => (category.id, category.name)),
    );
  }

  Map<int, String> _masterOptions(Iterable<(String, String)> rows) {
    final options = <int, String>{};
    for (final (rawId, name) in rows) {
      final id = int.tryParse(rawId);
      if (id != null && id > 0) options[id] = name.isEmpty ? rawId : name;
    }
    return options;
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final parts = _amount.text.trim().split('.');
    final decimal = parts.length == 2 ? parts.last : '';

    setState(() => _submitting = true);
    try {
      final result = await OrderService.createTarget(
        userId: _userId!,
        distributorId: _distributorId!,
        retailerId: _retailerId!,
        categoryId: _categoryId!,
        locationId: _locationId!,
        amount: '${parts.first}.${decimal.padRight(2, '0')}',
        fyDate: DateFormat('yyyy-MM-dd').format(_fyDate),
      );
      if (!mounted) return;
      AppWidgets.toast(
        context,
        result == SubmitResult.queued
            ? 'Target saved for sync'
            : 'Target created successfully',
      );
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      AppWidgets.toast(
        context,
        error is ApiException ? error.message : 'Unable to create target',
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _masterDropdown({
    required String label,
    required Map<int, String> items,
    required int? selectedId,
    required ValueChanged<int?> onChanged,
    required bool loading,
    Object? error,
    String? unavailableHint,
    Key? key,
  }) {
    final field = label.toLowerCase();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormWidgets.label(label, required: true),
        const SizedBox(height: 7),
        DropdownButtonFormField<int>(
          key: key,
          initialValue: selectedId,
          isExpanded: true,
          decoration: FormWidgets.inputDecoration().copyWith(
            errorText: error is ApiException ? error.message : null,
          ),
          hint: Text('Select a $field'),
          disabledHint: Text(
            loading
                ? 'Loading…'
                : error != null
                ? 'Unable to load $field options'
                : unavailableHint ?? 'No $field options found',
          ),
          items: [
            for (final item in items.entries)
              DropdownMenuItem(
                value: item.key,
                child: Text(item.value, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: loading || items.isEmpty ? null : onChanged,
          validator: (value) => value == null ? 'Select a $field' : null,
        ),
      ],
    );
  }

  Widget _locationFields() {
    return FutureBuilder<List<LocationDistributorMapping>>(
      future: _mappings,
      builder: (context, snapshot) {
        final loading =
            _mappings != null &&
            snapshot.connectionState != ConnectionState.done;
        final mappings = snapshot.connectionState == ConnectionState.done
            ? snapshot.data ?? const <LocationDistributorMapping>[]
            : const <LocationDistributorMapping>[];
        final distributors = _masterOptions(
          mappings.map((row) => (row.distributor.id, row.distributor.name)),
        );
        final retailers = _masterOptions(
          mappings
              .where(
                (row) => int.tryParse(row.distributor.id) == _distributorId,
              )
              .map((row) => (row.retailer.id, row.retailer.name)),
        );
        final unavailableHint = _userId == null
            ? 'Select a user first'
            : _locationId == null
            ? 'This user has no assigned location'
            : null;
        final locationName = mappings.isEmpty
            ? ''
            : mappings.first.locationName;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _masterDropdown(
              key: ValueKey(_mappingRevision),
              label: 'Distributor',
              items: distributors,
              selectedId: _distributorId,
              onChanged: (value) {
                if (_distributorId == value) return;
                setState(() {
                  _distributorId = value;
                  _retailerId = null;
                });
              },
              loading: loading,
              error: loading ? null : snapshot.error,
              unavailableHint: unavailableHint,
            ),
            if (!loading && snapshot.hasError)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => _selectUser(_userId),
                  child: const Text('Try again'),
                ),
              ),
            const SizedBox(height: 17),
            _masterDropdown(
              key: ValueKey((_mappingRevision, _distributorId)),
              label: 'Retailer',
              items: retailers,
              selectedId: _retailerId,
              onChanged: (value) => _retailerId = value,
              loading: loading,
              error: loading ? null : snapshot.error,
              unavailableHint:
                  unavailableHint ??
                  (_distributorId == null && distributors.isNotEmpty
                      ? 'Select a distributor first'
                      : null),
            ),
            const SizedBox(height: 17),
            FormWidgets.label('Location', required: true),
            const SizedBox(height: 7),
            InputDecorator(
              decoration: FormWidgets.inputDecoration(),
              child: Text(
                locationName.isNotEmpty
                    ? locationName
                    : _locationId?.toString() ?? unavailableHint ?? '',
              ),
            ),
          ],
        );
      },
    );
  }

  String? _validateAmount(String? value) {
    final amount = value?.trim() ?? '';
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(amount) ||
        !RegExp(r'[1-9]').hasMatch(amount)) {
      return 'Enter a positive amount with up to two decimal places';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_submitting,
    child: ManagementForm(
      formKey: _formKey,
      header: ManagementFormFields.header(
        'Create Target',
        'Set a sales target for a retailer and category',
      ),
      fields: IgnorePointer(
        ignoring: _submitting,
        child: ManagementFormFields.panel([
          FormWidgets.label('User', required: true),
          const SizedBox(height: 7),
          DropdownButtonFormField<String>(
            initialValue: _userId,
            isExpanded: true,
            decoration: FormWidgets.inputDecoration().copyWith(
              errorText: _usersError,
            ),
            hint: const Text('Select a user'),
            disabledHint: Text(
              _loadingUsers
                  ? 'Loading users…'
                  : _usersError != null
                  ? 'Users unavailable'
                  : 'No users found',
            ),
            items: [
              for (final user in _usersByCode.values)
                DropdownMenuItem(
                  value: user.userId,
                  child: Text(
                    user.fullName.isEmpty
                        ? user.userId
                        : '${user.fullName} (${user.userId})',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: _usersByCode.isEmpty ? null : _selectUser,
            validator: (value) => value == null ? 'Select a user' : null,
          ),
          if (_usersError != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _loadUsers,
                child: const Text('Try again'),
              ),
            ),
          const SizedBox(height: 17),
          _locationFields(),
          const SizedBox(height: 17),
          FutureBuilder<Map<int, String>>(
            future: _categories,
            builder: (context, snapshot) {
              final loading = snapshot.connectionState != ConnectionState.done;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _masterDropdown(
                    label: 'Category',
                    items: snapshot.data ?? const {},
                    selectedId: _categoryId,
                    onChanged: (value) => _categoryId = value,
                    loading: loading,
                    error: loading ? null : snapshot.error,
                  ),
                  if (!loading && snapshot.hasError)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () =>
                            setState(() => _categories = _loadCategories()),
                        child: const Text('Try again'),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 17),
          FormWidgets.textField(
            label: 'Amount',
            controller: _amount,
            hint: '0.00',
            required: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: _validateAmount,
          ),
          const SizedBox(height: 17),
          ManagementFormFields.dateField(
            context,
            label: 'FY date',
            value: _fyDate,
            onChanged: (date) => setState(() => _fyDate = date),
          ),
        ]),
      ),
      submitLabel: 'Create Target',
      onSubmit: _submit,
      submitting: _submitting,
      showBottomNav: false,
    ),
  );
}
