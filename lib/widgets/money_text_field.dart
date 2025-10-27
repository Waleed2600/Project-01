import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

/// Robust money input formatter that handles commas, dots, and partial input
class MoneyInputFormatter extends TextInputFormatter {
  static const int maxLength = 12; // Allows up to 999,999,999.99
  static const int decimalPlaces = 2;
  
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    
    // Allow empty input
    if (text.isEmpty) {
      return newValue;
    }
    
    // Replace comma with dot for internal consistency
    final normalizedText = text.replaceAll(',', '.');
    
    // Check length limit
    if (normalizedText.length > maxLength) {
      return oldValue;
    }
    
    // Allow partial input patterns: digits, single dot, partial decimals
    // This also filters out negative signs and other invalid characters
    final validPattern = RegExp(r'^[0-9]*([.][0-9]{0,2})?$');
    if (!validPattern.hasMatch(normalizedText)) {
      return oldValue;
    }
    
    // Prevent multiple dots
    if (normalizedText.split('.').length > 2) {
      return oldValue;
    }
    
    // Return with normalized text (comma converted to dot) while preserving cursor position
    final cursorOffset = newValue.selection.baseOffset;
    final adjustedOffset = text.length != normalizedText.length 
        ? cursorOffset // Maintain position if comma was replaced
        : cursorOffset;
        
    return TextEditingValue(
      text: normalizedText,
      selection: TextSelection.collapsed(
        offset: adjustedOffset.clamp(0, normalizedText.length),
      ),
    );
  }
}

/// Robust money text field with proper validation and formatting
class MoneyTextField extends StatefulWidget {

  const MoneyTextField({
    Key? key,
    required this.controller,
    required this.label,
    this.prefix = '£',
    this.hintText,
    this.validator,
    this.onValidChange,
    this.focusNode,
    this.textInputAction,
    this.enabled = true,
    this.readOnly = false,
  }) : super(key: key);
  final TextEditingController controller;
  final String label;
  final String prefix;
  final String? hintText;
  final FormFieldValidator<String>? validator;
  final ValueChanged<double?>? onValidChange;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final bool enabled;
  final bool readOnly;

  @override
  State<MoneyTextField> createState() => _MoneyTextFieldState();
}

class _MoneyTextFieldState extends State<MoneyTextField> {
  late FocusNode _focusNode;
  final bool _isInternalUpdate = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);
    widget.controller.addListener(_onTextChange);
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    } else {
      _focusNode.removeListener(_onFocusChange);
    }
    widget.controller.removeListener(_onTextChange);
    super.dispose();
  }

  void _onFocusChange() {
    // Optional: Format the display value when focus is lost
    // This could be implemented with locale-specific formatting using intl
    if (!_focusNode.hasFocus && widget.controller.text.isNotEmpty) {
      _validateAndNotify();
    }
  }

  void _onTextChange() {
    if (!_isInternalUpdate) {
      _validateAndNotify();
    }
  }

  void _validateAndNotify() {
    final text = widget.controller.text.trim();
    
    if (widget.onValidChange != null) {
      if (text.isEmpty) {
        widget.onValidChange!(null);
        return;
      }
      
      // Check for partial input (ending with dot)
      if (text.endsWith('.')) {
        widget.onValidChange!(null); // Partial input is not valid yet
        return;
      }
      
      final value = double.tryParse(text);
      if (value != null && value > 0) {
        widget.onValidChange!(value);
      } else {
        widget.onValidChange!(null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      focusNode: _focusNode,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: false,
      ),
      textInputAction: widget.textInputAction ?? TextInputAction.done,
      autofillHints: const [AutofillHints.transactionAmount],
      inputFormatters: [MoneyInputFormatter()],
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hintText ?? '0.00',
        prefixText: '${widget.prefix} ',
        border: const OutlineInputBorder(),
        semanticCounterText: 'Amount input',
      ),
      validator: widget.validator ?? _defaultValidator,
      // Important: Do NOT modify controller.text in onChanged!
      onChanged: null, // Let the controller listener handle changes
    );
  }

  String? _defaultValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter an amount';
    }
    
    final amount = double.tryParse(value.trim());
    if (amount == null) {
      return 'Please enter a valid number';
    }
    
    if (amount <= 0) {
      return 'Amount must be greater than zero';
    }
    
    return null;
  }
}
