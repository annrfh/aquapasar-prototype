import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../core/theme/app_motion.dart';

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
    final keyboardInset = bottomNavigationBar == null
        ? 0.0
        : MediaQuery.viewInsetsOf(context).bottom;
    final Widget animatedBody;
    if (body is Column) {
      final column = body as Column;
      animatedBody = Column(
        key: column.key,
        mainAxisAlignment: column.mainAxisAlignment,
        mainAxisSize: column.mainAxisSize,
        crossAxisAlignment: column.crossAxisAlignment,
        textDirection: column.textDirection,
        verticalDirection: column.verticalDirection,
        textBaseline: column.textBaseline,
        children: [
          for (var index = 0; index < column.children.length; index++)
            StaggeredEntrance(
              index: index,
              count: column.children.length,
              child: column.children[index],
            ),
        ],
      );
    } else {
      animatedBody = StaggeredEntrance(index: 0, count: 1, child: body);
    }
    final content = Padding(padding: padding, child: animatedBody);

    return Scaffold(
      backgroundColor: backgroundColor,
      bottomNavigationBar: bottomNavigationBar,
      resizeToAvoidBottomInset: bottomNavigationBar == null,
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
                      padding: EdgeInsets.only(bottom: keyboardInset),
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
