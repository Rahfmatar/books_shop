import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/features/profile/cubit/profile_cubit.dart';
import 'package:frontend/features/profile/cubit/profile_state.dart';

class PaymentInfoSheet extends StatelessWidget {
  final String? paymentInfo;

  const PaymentInfoSheet({super.key, this.paymentInfo});

  static Future<void> show(BuildContext context) {
    final state = context.read<ProfileCubit>().state;
    String? paymentInfo;

    if (state is ProfileSuccess &&
        state.user.paymentInfo != null &&
        state.user.paymentInfo!.trim().isNotEmpty) {
      paymentInfo = state.user.paymentInfo;
    }

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => PaymentInfoSheet(paymentInfo: paymentInfo),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "profile.payment".tr(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFFB3471E).withOpacity(0.25),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.credit_card_outlined,
                  color: Theme.of(context).primaryColor,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    paymentInfo ?? "profile.no_payment_info".tr(),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: paymentInfo != null
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: paymentInfo != null ? null : Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
