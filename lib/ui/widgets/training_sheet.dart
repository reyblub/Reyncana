import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

Future<T?> trainingSheet<T>(BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  String? subtitle,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (ctx) => FractionallySizedBox(
    heightFactor: 1,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 8, 12),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: Theme.of(ctx).textTheme.headlineMedium),
                if (subtitle != null) Text(subtitle, style: Theme.of(ctx).textTheme.bodySmall),
              ])),
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
            ]),
          ),
          Divider(color: ctx.appColors.dividerSubtle),
          Expanded(child: builder(ctx)),
        ]),
      ),
    ),
  ),
);
