import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

void main() => runApp(const ConfirmDialogTestApp());

class ConfirmDialogTestApp extends StatelessWidget {
  const ConfirmDialogTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'confirmDialog 测试示例',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const TestPage(),
    );
  }
}

class TestPage extends StatefulWidget {
  const TestPage({super.key});

  @override
  State<TestPage> createState() => _TestPageState();
}

class _TestPageState extends State<TestPage> {
  final TextEditingController _searchNameController = TextEditingController();
  final TextEditingController _searchRemarkController = TextEditingController();

  void _showProblemDialog() {
    showDialog(
      context: context,
      builder: (context) => TConfirmDialog(
        title: '搜索设备',
        contentWidget: Column(
          children: [
            TInput(
              prefix: const Icon(TIcons.device),
              controller: _searchNameController,
              hintText: '设备名称',
            ),
            TInput(
              prefix: const Icon(TIcons.pen_quill),
              controller: _searchRemarkController,
              hintText: '设备备注',
            ),
          ],
        ),
        buttonText: '确认',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TConfirmDialog测试')),
      body: Center(
        child: TButton(
          onPressed: _showProblemDialog,
          child: const Text('显示问题弹窗'),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchNameController.dispose();
    _searchRemarkController.dispose();
    super.dispose();
  }
}
