import 'package:go_router/go_router.dart';

import '../../core/ui.dart';
import '../../domain/content/tools.dart';

/// The small button on every tool page: what the tool is for, and how to turn it off.
class ToolMenu extends StatelessWidget {
  const ToolMenu(this.tool, {super.key});
  final ToolKey tool;
  @override
  Widget build(BuildContext context) =>
      AppIconButton(LucideIcons.info, label: tr('About this tool'), onTap: () => context.push('/tool/${tool.name}'));
}
