import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/app/themes/app_colors.dart';
import 'package:fundsy/core/domain/id_generator.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/core/widgets/async_entity_scaffold.dart';
import 'package:fundsy/features/categories/domain/default_categories.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/categories/presentation/widgets/icon_color_pickers.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/l10n/enum_labels.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// Creates a category when [category] is null, otherwise edits it.
///
/// A new category starts as [initialType] and can be switched between income
/// and expense, unless [lockType] is set: then the other type is disabled.
/// Only the Plan tab's Budgets list locks it (`?type=expense&lockType=true`);
/// the Categories screen's add button never does.
/// An existing category's type is fixed.
class CategoryForm extends ConsumerStatefulWidget {
  const CategoryForm(this.category, {super.key, this.initialType = CategoryType.expense, this.lockType = false});

  final Category? category;
  final CategoryType initialType;
  final bool lockType;

  @override
  ConsumerState<CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<CategoryForm> {
  static const _fieldRadius = 16.0;
  static const _iconSize = 56.0;

  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.category?.name);
  late CategoryType _type = widget.category?.type ?? widget.initialType;
  late String? _icon = widget.category?.icon;
  late Color _color = widget.category?.color ?? AppColors.primary;
  bool _showIconError = false;
  bool _saving = false;

  bool get _isEditing => widget.category != null;

  /// Earned Interest keeps its name; its icon and color can change.
  bool get _nameLocked => _isEditing && DefaultCategory.isProtected(widget.category!.id);

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickIcon() async {
    final icon = await showIconPicker(context, selected: _icon, color: _color);
    if (icon != null) {
      setState(() {
        _icon = icon;
        _showIconError = false;
      });
    }
  }

  Future<void> _pickColor() async {
    final color = await showColorPickerDialog(context, _color);
    if (color != null) setState(() => _color = color);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final nameValid = _formKey.currentState!.validate();
    setState(() => _showIconError = _icon == null);
    if (!nameValid || _icon == null) return;

    final existing = widget.category;
    final category = Category(
      id: existing?.id ?? IdGenerator.newId(),
      type: existing?.type ?? _type,
      name: _nameController.text.trim(),
      icon: _icon!,
      color: _color,
      isHidden: existing?.isHidden ?? false,
    );

    setState(() => _saving = true);
    try {
      if (_isEditing) {
        await ref.read(updateCategoryProvider)(category);
      } else {
        await ref.read(addCategoryProvider)(category);
      }
      requestAutomationRun(ref);
      if (mounted) context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showCategorySnackBar(context, categoryErrorMessage(context, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final labelStyle = context.textStyles.bodyMedium!.copyWith(
      fontWeight: FontWeight.w500,
      color: context.colors.onSurface,
    );

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? context.l10n.editCategory : context.l10n.newCategory)),
      body: ResponsiveCenter(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              if (!_isEditing) ...[
                Text(context.l10n.typeLabel, style: labelStyle),
                const SizedBox(height: 8.0),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<CategoryType>(
                    segments: [
                      for (final type in CategoryType.values)
                        ButtonSegment(
                          value: type,
                          label: Text(type.l10nLabel(context)),
                          enabled: !widget.lockType || type == widget.initialType,
                        ),
                    ],
                    selected: {_type},
                    showSelectedIcon: false,
                    onSelectionChanged: (selection) => setState(() => _type = selection.single),
                    style: SegmentedButton.styleFrom(
                      backgroundColor: context.fieldFill,
                      foregroundColor: context.colors.onSurface,
                      disabledForegroundColor: context.muted.withValues(alpha: 0.6),
                      disabledBackgroundColor: context.fieldFill,
                      selectedBackgroundColor: context.primaryButton,
                      selectedForegroundColor: context.onPrimaryButton,
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_fieldRadius)),
                      textStyle: context.textStyles.bodyMedium!.copyWith(fontWeight: FontWeight.w500),
                      minimumSize: const Size.fromHeight(48.0),
                    ),
                  ),
                ),
                const SizedBox(height: 24.0),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.l10n.commonIcon, style: labelStyle),
                      const SizedBox(height: 8.0),
                      IconPickerButton(
                        icon: _icon,
                        color: _color,
                        size: _iconSize,
                        hasError: _showIconError,
                        onPressed: _saving ? null : _pickIcon,
                      ),
                    ],
                  ),
                  const SizedBox(width: 16.0),
                  Expanded(
                    child: AppTextField(
                      controller: _nameController,
                      label: context.l10n.commonName,
                      hint: context.l10n.categoryNameHint,
                      leadingIcon: Symbols.label_rounded,
                      readOnly: _nameLocked,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      validator: (value) => (value ?? '').trim().isEmpty ? context.l10n.enterCategoryName : null,
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                ],
              ),
              if (_nameLocked) ...[
                const SizedBox(height: 8.0),
                CardLabel(context.l10n.categoryNameLocked, maxLines: 3),
              ],
              if (_showIconError) ...[
                const SizedBox(height: 8.0),
                Text(
                  context.l10n.chooseAnIconError,
                  style: context.textStyles.bodySmall!.copyWith(color: context.colors.error),
                ),
              ],
              const SizedBox(height: 24.0),
              Text(context.l10n.commonColor, style: labelStyle),
              const SizedBox(height: 8.0),
              ColorPickerField(color: _color, onPressed: _saving ? null : _pickColor),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ResponsiveCenter(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 24.0),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52.0,
                    child: OutlinedButton(
                      onPressed: _saving ? null : () => context.pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.accentForeground,
                        side: BorderSide(color: context.accentForeground),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.0)),
                        textStyle: context.textStyles.bodyLarge!.copyWith(fontWeight: FontWeight.w500),
                      ),
                      child: Text(context.l10n.commonCancel),
                    ),
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: AppButton(
                    label: _isEditing ? context.l10n.commonSave : context.l10n.commonAdd,
                    isLoading: _saving,
                    onPressed: _submit,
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

/// The edit route: loads the category by id, then shows [CategoryForm].
class EditCategoryLoader extends ConsumerWidget {
  const EditCategoryLoader({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncEntityScaffold<Category>(
      value: ref.watch(categoryProvider(categoryId)),
      title: context.l10n.editCategory,
      notFoundMessage: context.l10n.categoryMissing,
      builder: (category) => CategoryForm(category),
    );
  }
}
