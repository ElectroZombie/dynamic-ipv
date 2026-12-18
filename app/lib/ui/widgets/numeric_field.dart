import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A text field that only accepts numeric input.
///
/// Letters and symbols are rejected while typing, the separator is limited to
/// a single comma or dot, and the parsed value is validated before it leaves
/// the form.
class NumericField extends StatelessWidget {
  const NumericField({
    super.key,
    required this.controller,
    required this.label,
    this.hintText,
    this.suffixText,
    this.decimals = true,
    this.maxDecimals = 2,
    this.allowNegative = false,
    this.required = true,
    this.validator,
    this.onChanged,
    this.focusNode,
    this.textInputAction,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String label;
  final String? hintText;
  final String? suffixText;

  /// `false` restricts the input to whole numbers.
  final bool decimals;
  final int maxDecimals;
  final bool allowNegative;

  /// When `false` an empty value is accepted.
  final bool required;
  final String? Function(String? value)? validator;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      onChanged: onChanged,
      textInputAction: textInputAction,
      keyboardType: TextInputType.numberWithOptions(
        decimal: decimals,
        signed: allowNegative,
      ),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          _pattern(allowNegative: allowNegative, decimals: decimals),
        ),
        LengthLimitingTextInputFormatter(decimals ? 14 : 9),
      ],
      validator:
          validator ??
          (value) => validateNumeric(
            value,
            label: label,
            decimals: decimals,
            maxDecimals: maxDecimals,
            allowNegative: allowNegative,
            required: required,
          ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        suffixText: suffixText,
        border: const OutlineInputBorder(),
      ),
    );
  }

  static RegExp _pattern({
    required bool allowNegative,
    required bool decimals,
  }) {
    if (decimals) {
      return allowNegative
          ? RegExp(r'^-?[0-9]*([.,][0-9]*)?$')
          : RegExp(r'^[0-9]*([.,][0-9]*)?$');
    }
    return allowNegative ? RegExp(r'^-?[0-9]*$') : RegExp(r'^[0-9]*$');
  }
}

/// Validates a numeric field. Returns `null` when the value is acceptable.
String? validateNumeric(
  String? value, {
  required String label,
  bool decimals = true,
  int maxDecimals = 2,
  bool allowNegative = false,
  bool required = true,
}) {
  final raw = value?.trim() ?? '';
  if (raw.isEmpty) {
    return required ? 'Escribe $label' : null;
  }

  final normalized = raw.replaceAll(',', '.');
  if (!decimals && normalized.contains('.')) {
    return '$label debe ser un número entero';
  }

  final parsed = double.tryParse(normalized);
  if (parsed == null) {
    return '$label debe ser un número';
  }

  if (!allowNegative && parsed < 0) {
    return '$label no puede ser negativo';
  }

  final dot = normalized.indexOf('.');
  if (dot >= 0 && normalized.length - dot - 1 > maxDecimals) {
    return '$label admite como máximo $maxDecimals decimales';
  }

  return null;
}

/// Parses a numeric field into a double. Accepts comma or dot as separator.
double parseNumeric(String? value) {
  return double.tryParse((value ?? '').trim().replaceAll(',', '.')) ?? 0;
}

/// Parses a numeric field into an int.
int parseNumericInt(String? value) {
  final normalized = (value ?? '').trim().replaceAll(',', '.');
  if (normalized.isEmpty) return 0;
  final asDouble = double.tryParse(normalized);
  return asDouble?.truncate() ?? 0;
}
