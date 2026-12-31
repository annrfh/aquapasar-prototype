import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';

/// Standard scrollable page frame for AquaPasar screens.
///
/// Places an optional [header] across the top edge (extending behind the status
/// bar), scrolls [body] safely between 320 and 430 dp widths, and anchors an
/// optional [bottomNavigationBar].
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    this.header,
    required this.body,
    this.bottomNavigationBar,
    this.padding = const EdgeInsets.fromLTRB(
      AppMetrics.pagePaddingHCompact,
      12,
      AppMetrics.pagePaddingHCompact,
      24,
    ),
    this.scrollable = true,
    this.backgroundColor = AppColors.pageBg,
  });

  final Widget? header;
  final Widget body;
  final Widget? bottomNavigationBar;
  final EdgeInsetsGeometry padding;
  final bool scrollable;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: body);

    return Scaffold(
      backgroundColor: backgroundColor,
      bottomNavigationBar: bottomNavigationBar,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?header,
          Expanded(
            child: SafeArea(
              top: header == null,
              bottom: bottomNavigationBar == null,
              child: scrollable
                  ? SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: content,
                    )
                  : content,
            ),
          ),
        ],
      ),
    );
  }
}
