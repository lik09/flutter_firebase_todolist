import 'package:flutter/material.dart';

enum InputFieldType { email, password, number, text }

class BuildInputFieldWidget extends StatefulWidget {
  final TextEditingController controller;
  final String? hintText;
  final InputFieldType type;
  final String? Function(String?)? validator;
  final double? contentPaddingTop;
  const BuildInputFieldWidget({
    super.key,
    required this.controller,
    this.hintText,
    this.type = InputFieldType.text,
    this.validator,
    this.contentPaddingTop,
  });

  @override
  State<BuildInputFieldWidget> createState() => _BuildInputFieldWidgetState();
}

class _BuildInputFieldWidgetState extends State<BuildInputFieldWidget> {
  bool _obscureText = true;
  String? _errorText; // <-- store error

  @override
  Widget build(BuildContext context) {
    // Determine keyboard type
    TextInputType keyboardType;
    switch (widget.type) {
      case InputFieldType.email:
        keyboardType = TextInputType.emailAddress;
        break;
      case InputFieldType.password:
        keyboardType = TextInputType.text;
        break;
      case InputFieldType.number:
        keyboardType = TextInputType.number;
        break;
      default:
        keyboardType = TextInputType.text;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 50,
          decoration: BoxDecoration(
            border: Border.all(
              width: 2,
              color: _errorText == null
                  ? Colors.transparent
                  : Colors.red, // 👈 red when error
            ),
            borderRadius: BorderRadius.circular(25),
            color: Colors.grey.shade200,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextFormField(
              controller: widget.controller,
              keyboardType: keyboardType,
              obscureText: widget.type == InputFieldType.password
                  ? _obscureText
                  : false,
              validator: (value) {
                final error = widget.validator?.call(value);
                setState(() {
                  _errorText = error; // 👈 update error message
                });
                return error;
              },
              decoration: InputDecoration(
                hintText: widget.hintText,
                border: InputBorder.none,
                isCollapsed: true,

                contentPadding: EdgeInsets.only(
                  top: widget.contentPaddingTop ?? 10,
                ),
                errorStyle: const TextStyle(height: 0, fontSize: 0),
                suffixIcon: widget.type == InputFieldType.password
                    ? IconButton(
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                        icon: Icon(
                          _obscureText
                              ? Icons.visibility_off
                              : Icons.visibility,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureText = !_obscureText;
                          });
                        },
                      )
                    : null,
              ),
            ),
          ),
        ),

        /// ERROR TEXT BELOW INPUT
        if (_errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 10, top: 3),
            child: Text(
              _errorText!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
