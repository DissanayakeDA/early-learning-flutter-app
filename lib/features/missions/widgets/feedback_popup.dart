import 'package:flutter/material.dart';

class FeedbackPopup extends StatelessWidget {
  final bool isSuccess;
  final VoidCallback onAction;

  const FeedbackPopup({
    Key? key,
    required this.isSuccess,
    required this.onAction,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, 10)),
            ],
            border: Border.all(
              color: isSuccess ? Colors.green.shade400 : Colors.orange.shade400,
              width: 5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon with glow
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (isSuccess ? Colors.amber : Colors.orange).withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Icon(
                  isSuccess ? Icons.star_rounded : Icons.refresh_rounded,
                  size: 100,
                  color: isSuccess ? Colors.amber : Colors.orange,
                ),
              ),
              const SizedBox(height: 24),
              // Sinhala Text
              Text(
                isSuccess ? "නියමයි!\nඔයා හරිම දක්ෂයි!" : "කමක් නෑ,\nඅපි ආයෙත් උත්සාහ කරමුද?",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: isSuccess ? Colors.green.shade800 : Colors.orange.shade900,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 32),
              // Action Button
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                  onAction();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isSuccess 
                          ? [Colors.green.shade400, Colors.green.shade600]
                          : [Colors.orange.shade400, Colors.orange.shade600],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: (isSuccess ? Colors.green : Colors.orange).withOpacity(0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Text(
                    isSuccess ? "ඉදිරියට" : "ආයෙත් කරන්න",
                    style: const TextStyle(
                      fontSize: 22, 
                      fontWeight: FontWeight.bold, 
                      color: Colors.white,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
