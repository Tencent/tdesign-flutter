import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../support/token_consumption_evidence.dart';

void main() {
  inputTokenConsumptionTests();
  Widget wrap(Widget child, {TInputThemeData? inputTheme}) {
    var theme = TThemeBuilder.light(TThemeData.defaultData());
    if (inputTheme != null) {
      theme = theme.mergeExtension(inputTheme);
    }
    return MaterialApp(
      theme: theme,
      home: Scaffold(body: child),
    );
  }

  TextField field(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField));

  Text hint(WidgetTester tester) => tester.widget<Text>(
    find
        .text(
          tester.widget<TInput>(find.byType(TInput).first).hintText!,
          skipOffstage: false,
        )
        .last,
  );

  group('TInput Material 密度隔离', () {
    for (final density in [
      const VisualDensity(horizontal: -4, vertical: -4),
      VisualDensity.standard,
      const VisualDensity(horizontal: 4, vertical: 4),
    ]) {
      testWidgets('内置编辑器和操作图标忽略密度 ${density.vertical}', (tester) async {
        final theme = TThemeBuilder.light(TThemeData.defaultData()).copyWith(
          visualDensity: density,
          iconButtonTheme: IconButtonThemeData(
            style: ButtonStyle(visualDensity: density),
          ),
        );
        String? changed;
        VisualDensity? prefixDensity;
        VisualDensity? suffixDensity;
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    TInput(
                      key: const ValueKey('clear-input'),
                      initialValue: 'Test',
                      clearButtonMode: TInputClearButtonMode.always,
                      onChanged: (value) => changed = value,
                    ),
                    const TInput(
                      key: ValueKey('password-input'),
                      initialValue: 'Test',
                      obscureText: true,
                      showPasswordToggle: true,
                    ),
                    TInput(
                      initialValue: 'Test',
                      prefix: Builder(
                        builder: (context) {
                          prefixDensity = Theme.of(context).visualDensity;
                          return const Text('prefix');
                        },
                      ),
                      suffix: Builder(
                        builder: (context) {
                          suffixDensity = Theme.of(context).visualDensity;
                          return const Text('suffix');
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final key in ['clear-input', 'password-input']) {
          expect(tester.getSize(find.byKey(ValueKey(key))).height, 56);
          final editor = find.descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(TextField),
          );
          expect(tester.getSize(editor).height, 24);
          expect(
            Theme.of(tester.element(editor)).visualDensity,
            VisualDensity.standard,
          );
        }
        expect(
          tester.getSize(find.byIcon(TIcons.close_circle_filled)),
          const Size.square(20),
        );
        expect(
          tester.getSize(find.byIcon(TIcons.browse_off)),
          const Size.square(24),
        );
        expect(prefixDensity, density);
        expect(suffixDensity, density);
        await tester.tap(find.byTooltip('清除'));
        await tester.pumpAndSettle();
        expect(changed, '');
        final passwordEditor = find.descendant(
          of: find.byKey(const ValueKey('password-input')),
          matching: find.byType(TextField),
        );
        expect(tester.widget<TextField>(passwordEditor).obscureText, isTrue);
        await tester.tap(find.byTooltip('显示密码'));
        await tester.pumpAndSettle();
        expect(tester.widget<TextField>(passwordEditor).obscureText, isFalse);
        await tester.enterText(passwordEditor, 'Next');
        expect(find.text('Next'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('TInput v1 control', () {
    testWidgets('multiline 较小 maxLines 会收敛默认 minLines', (tester) async {
      await tester.pumpWidget(
        wrap(const TInput(inputType: TextInputType.multiline, maxLines: 2)),
      );

      expect(field(tester).minLines, 2);
      expect(field(tester).maxLines, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'keyboard type does not independently enable multiline layout',
      (tester) async {
        await tester.pumpWidget(
          wrap(const TInput(inputType: TextInputType.multiline)),
        );

        expect(field(tester).keyboardType, TextInputType.multiline);
        expect(field(tester).maxLines, 1);
        expect(field(tester).minLines, isNull);
      },
    );

    testWidgets('controller text and callbacks are forwarded', (tester) async {
      final controller = TextEditingController(text: 'initial');
      String? changed;
      String? submitted;
      var completed = false;
      await tester.pumpWidget(
        wrap(
          TInput(
            controller: controller,
            onChanged: (value) => changed = value,
            onSubmitted: (value) => submitted = value,
            onEditingComplete: () => completed = true,
            inputAction: TextInputAction.done,
          ),
        ),
      );

      expect(find.text('initial'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'next');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      expect(controller.text, 'next');
      expect(changed, 'next');
      expect(submitted, 'next');
      expect(completed, isTrue);
      controller.dispose();
    });

    testWidgets('initialValue initializes internal controller once', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const TInput(initialValue: 'first')));
      expect(find.text('first'), findsOneWidget);

      await tester.pumpWidget(wrap(const TInput(initialValue: 'second')));
      expect(find.text('first'), findsOneWidget);
      expect(find.text('second'), findsNothing);
    });

    testWidgets('switching external controllers updates rendered text', (
      tester,
    ) async {
      final first = TextEditingController(text: 'first');
      final second = TextEditingController(text: 'second');
      await tester.pumpWidget(wrap(TInput(controller: first)));
      await tester.pumpWidget(wrap(TInput(controller: second)));
      expect(find.text('second'), findsOneWidget);
      first.dispose();
      second.dispose();
    });

    test('controller and initialValue are mutually exclusive', () {
      final controller = TextEditingController();
      expect(
        () => TInput(controller: controller, initialValue: 'invalid'),
        throwsAssertionError,
      );
      controller.dispose();
    });

    test('password toggle only supports single-line input', () {
      expect(
        () => TInput(maxLines: 2, showPasswordToggle: true),
        throwsAssertionError,
      );
    });
  });

  group('TInput Material semantics', () {
    testWidgets('content and behavior map to TextField', (tester) async {
      await tester.pumpWidget(
        wrap(
          TInput(
            hintText: 'property hint',
            prefix: const Icon(Icons.search),
            suffix: const Icon(Icons.info),
            maxLength: 20,
            autofocus: true,
            inputType: TextInputType.emailAddress,
            textAlign: TextAlign.center,
            inputFormatters: [LengthLimitingTextInputFormatter(5)],
          ),
        ),
      );

      final textField = field(tester);
      expect(find.text('property hint'), findsOneWidget);
      expect(find.byType(InputDecorator), findsNothing);

      expect(textField.maxLength, isNull);
      expect(
        textField.inputFormatters,
        contains(isA<LengthLimitingTextInputFormatter>()),
      );
      expect(textField.autofocus, isTrue);
      expect(textField.keyboardType, TextInputType.emailAddress);
      expect(textField.textAlign, TextAlign.center);
      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.byIcon(Icons.info), findsOneWidget);
    });

    testWidgets('global inputDecorationTheme does not leak into TInput', (
      tester,
    ) async {
      final token = TThemeData.defaultData();
      final theme = TThemeBuilder.light(token).copyWith(
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Colors.red,
          contentPadding: EdgeInsets.all(20),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(body: TInput(hintText: 'search')),
        ),
      );

      expect(find.byType(InputDecorator), findsNothing);
    });

    testWidgets('native hint style does not override TDesign hint token', (
      tester,
    ) async {
      final theme = TThemeBuilder.light(TThemeData.defaultData()).copyWith(
        inputDecorationTheme: const InputDecorationTheme(
          hintStyle: TextStyle(color: Colors.purple),
          filled: true,
          fillColor: Colors.red,
          contentPadding: EdgeInsets.all(20),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(body: TInput(hintText: 'search')),
        ),
      );

      expect(find.byType(InputDecorator), findsNothing);
      expect(
        hint(tester).style?.color,
        TThemeData.defaultData().textColorPlaceholder,
      );
    });

    testWidgets('文本和提示词遵循 TDesign 颜色契约', (tester) async {
      final token = TThemeData.defaultData();
      await tester.pumpWidget(wrap(const TInput(hintText: 'hint')));

      expect(field(tester).style?.color, token.textColorPrimary);
      expect(hint(tester).style?.color, token.textColorPlaceholder);

      await tester.pumpWidget(
        wrap(const TInput(hintText: 'hint', enabled: false)),
      );
      expect(field(tester).style?.color, token.textColorDisabled);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).style.color,
        token.textColorDisabled,
      );

      await tester.pumpWidget(
        wrap(
          const TInput(
            initialValue: 'disabled',
            hintText: 'hint',
            enabled: false,
            style: TextStyle(color: Colors.black),
          ),
        ),
      );
      expect(field(tester).style?.color, token.textColorDisabled);
      expect(hint(tester).style?.color, token.textColorDisabled);

      for (final status in const [
        TInputStatus.success,
        TInputStatus.warning,
        TInputStatus.error,
      ]) {
        await tester.pumpWidget(
          wrap(TInput(initialValue: 'status', status: status)),
        );
        expect(field(tester).style?.color, token.textColorPrimary);
      }

      await tester.pumpWidget(
        wrap(const TInput(initialValue: 'readonly', readOnly: true)),
      );
      expect(field(tester).style?.color, token.textColorPrimary);
    });

    testWidgets(
      'explicit Flutter typography does not override token defaults',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              textTheme: const TextTheme(
                bodyLarge: TextStyle(
                  color: Colors.black,
                  fontSize: 19,
                  height: 1.5,
                ),
              ),
              extensions: [TThemeData.defaultData()],
            ),
            home: const Scaffold(body: TInput(hintText: 'hint')),
          ),
        );

        expect(
          field(tester).style?.fontSize,
          TThemeData.defaultData().fontBodyLarge?.size,
        );
        expect(
          field(tester).style?.height,
          TThemeData.defaultData().fontBodyLarge?.height,
        );
        expect(
          hint(tester).style?.fontSize,
          TThemeData.defaultData().fontBodyLarge?.size,
        );
        expect(
          hint(tester).style?.height,
          TThemeData.defaultData().fontBodyLarge?.height,
        );
        expect(
          hint(tester).style?.color,
          TThemeData.defaultData().textColorPlaceholder,
        );
      },
    );

    testWidgets(
      'instance text style and component hint style preserve token typography',
      (tester) async {
        final token = TThemeData.defaultData();
        await tester.pumpWidget(
          wrap(
            const TInput(
              hintText: 'hint',
              initialValue: 'value',
              style: TextStyle(color: Colors.white),
            ),
            inputTheme: const TInputThemeData(
              hintStyle: TextStyle(color: Colors.grey),
            ),
          ),
        );

        final inputStyle = field(tester).style;
        final hintStyle = hint(tester).style;
        expect(inputStyle?.color, Colors.white);
        expect(inputStyle?.fontSize, token.fontBodyLarge?.size);
        expect(inputStyle?.height, token.fontBodyLarge?.height);
        expect(inputStyle?.fontWeight, token.fontBodyLarge?.fontWeight);
        expect(hintStyle?.color, Colors.grey);
        expect(hintStyle?.fontSize, token.fontBodyLarge?.size);
        expect(hintStyle?.height, token.fontBodyLarge?.height);
        expect(hintStyle?.fontWeight, token.fontBodyLarge?.fontWeight);
      },
    );

    testWidgets('instance text color applies across semantic statuses', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const TInput(
            initialValue: 'error',
            status: TInputStatus.error,
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
      expect(field(tester).style?.color, Colors.white);

      await tester.pumpWidget(
        wrap(
          const TInput(
            initialValue: 'explicit error',
            status: TInputStatus.error,
            style: TextStyle(color: Colors.purple),
          ),
        ),
      );
      expect(field(tester).style?.color, Colors.purple);
    });

    testWidgets('enabled and readOnly follow TextField semantics', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const TInput(enabled: false, readOnly: true)),
      );
      expect(field(tester).enabled, isFalse);
      expect(field(tester).readOnly, isTrue);
    });

    testWidgets('focus and text changes do not recreate the TextField', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const TInput(
            initialValue: 'content',
            clearButtonMode: TInputClearButtonMode.focused,
          ),
        ),
      );
      final editor = field(tester);

      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(identical(editor, field(tester)), isTrue);

      await tester.enterText(find.byType(TextField), 'changed');
      await tester.pump();
      expect(identical(editor, field(tester)), isTrue);
    });

    testWidgets(
      'disabled color is not overridden by Material body text color',
      (tester) async {
        final token = TThemeData.defaultData();
        final baseTheme = TThemeBuilder.light(token);
        final theme = baseTheme.copyWith(
          textTheme: baseTheme.textTheme.copyWith(
            bodyLarge: const TextStyle(color: Colors.black),
          ),
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: const Scaffold(
              body: TInput(initialValue: '不可编辑', enabled: false),
            ),
          ),
        );

        expect(field(tester).style?.color, token.textColorDisabled);
      },
    );

    testWidgets('obscureText remains independent from keyboard type', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const TInput(
            obscureText: true,
            inputType: TextInputType.visiblePassword,
          ),
        ),
      );
      expect(field(tester).obscureText, isTrue);
      expect(field(tester).keyboardType, TextInputType.visiblePassword);
    });

    testWidgets(
      'password toggle owns visibility state and uses TDesign icons',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            const TInput(
              initialValue: 'secret',
              obscureText: true,
              showPasswordToggle: true,
            ),
          ),
        );

        expect(field(tester).obscureText, isTrue);
        expect(find.byIcon(TIcons.browse_off), findsOneWidget);
        expect(find.byTooltip('显示密码'), findsOneWidget);
        final passwordButton = find.ancestor(
          of: find.byIcon(TIcons.browse_off),
          matching: find.byType(IconButton),
        );
        final inputShell = find
            .descendant(
              of: find.byType(TInput),
              matching: find.byType(DecoratedBox),
            )
            .first;
        expect(tester.getSize(passwordButton), const Size.square(24));
        expect(tester.getSize(inputShell).height, 56);

        await tester.tap(find.byTooltip('显示密码'));
        await tester.pump();

        expect(field(tester).obscureText, isFalse);
        expect(find.byIcon(TIcons.browse), findsOneWidget);
        expect(find.byTooltip('隐藏密码'), findsOneWidget);

        await tester.tap(find.byTooltip('隐藏密码'));
        await tester.pump();
        expect(field(tester).obscureText, isTrue);
      },
    );

    testWidgets('maxLength indicator counts user-perceived characters', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const TInput(
            initialValue: '👨‍👩‍👧‍👦',
            maxLength: 10,
            indicator: true,
          ),
        ),
      );

      expect(find.text('1/10'), findsOneWidget);
      expect(find.text('7/10'), findsNothing);
    });

    testWidgets('prefix and suffix use their intended token spacing', (
      tester,
    ) async {
      final token = TThemeData.defaultData().copyWith(
        name: 'input-slot-spacing',
        spacerMap: {'spacer': 10, 'spacer2': 20},
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: TThemeBuilder.light(token),
          home: const Scaffold(
            body: TInput(prefix: Icon(Icons.search), suffix: Icon(Icons.info)),
          ),
        ),
      );

      expect(tester.getSize(find.byIcon(Icons.search)), const Size(24, 24));
      expect(tester.getSize(find.byIcon(Icons.info)), const Size(24, 24));
      final prefixRight = tester.getTopRight(find.byIcon(Icons.search)).dx;
      final editorLeft = tester.getTopLeft(find.byType(EditableText)).dx;
      final editorRight = tester.getTopRight(find.byType(EditableText)).dx;
      final suffixLeft = tester.getTopLeft(find.byIcon(Icons.info)).dx;
      expect(editorLeft - prefixRight, token.spacer2);
      expect(suffixLeft - editorRight, token.spacer);
      final inputShell = find
          .descendant(
            of: find.byType(TInput),
            matching: find.byType(DecoratedBox),
          )
          .first;
      expect(tester.getSize(inputShell).height, 56);
      expect(
        tester
            .widget<IconTheme>(
              find
                  .ancestor(
                    of: find.byIcon(Icons.search),
                    matching: find.byType(IconTheme),
                  )
                  .first,
            )
            .data
            .color,
        token.textColorPrimary,
      );
      expect(
        tester
            .widget<IconTheme>(
              find
                  .ancestor(
                    of: find.byIcon(Icons.info),
                    matching: find.byType(IconTheme),
                  )
                  .first,
            )
            .data
            .color,
        token.textColorPlaceholder,
      );
    });
  });

  group('TInput clear button', () {
    testWidgets(
      'single-line actions stay centered and multiline actions align top',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            const TInput(
              initialValue: 'content',
              clearButtonMode: TInputClearButtonMode.always,
            ),
          ),
        );

        final singleEditor = tester.getRect(find.byType(EditableText));
        final singleClear = tester.getRect(find.byType(IconButton));
        expect(singleClear.center.dy, closeTo(singleEditor.center.dy, 0.01));

        await tester.pumpWidget(
          wrap(
            const TInput(
              initialValue: 'line one\nline two',
              maxLines: 2,
              clearButtonMode: TInputClearButtonMode.always,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final multilineEditor = tester.getRect(find.byType(EditableText));
        final multilineClear = tester.getRect(find.byType(IconButton));
        expect(multilineClear.top, closeTo(multilineEditor.top, 0.01));
      },
    );

    testWidgets('clears current controller and notifies onChanged', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'content');
      String? changed;
      await tester.pumpWidget(
        wrap(
          TInput(
            controller: controller,
            clearButtonMode: TInputClearButtonMode.always,
            onChanged: (value) => changed = value,
          ),
        ),
      );

      expect(tester.getSize(find.byType(IconButton)), const Size(32, 20));
      await tester.tap(find.byIcon(TIcons.close_circle_filled));
      await tester.pump();
      expect(controller.text, isEmpty);
      expect(changed, '');
      controller.dispose();
    });

    testWidgets('suffix suppresses clear button', (tester) async {
      await tester.pumpWidget(
        wrap(
          const TInput(
            initialValue: 'content',
            clearButtonMode: TInputClearButtonMode.always,
            suffix: Icon(Icons.info),
          ),
        ),
      );
      expect(find.byIcon(TIcons.close_circle_filled), findsNothing);
      expect(find.byIcon(Icons.info), findsOneWidget);
    });

    testWidgets(
      'instance controls visibility; Theme controls clear icon size',
      (tester) async {
        await tester.pumpWidget(wrap(const TInput(initialValue: 'content')));
        expect(find.byIcon(TIcons.close_circle_filled), findsNothing);

        await tester.pumpWidget(
          wrap(
            const TInput(
              initialValue: 'content',
              clearButtonMode: TInputClearButtonMode.always,
            ),
            inputTheme: const TInputThemeData(clearIconSize: 28),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.widget<IconButton>(find.byType(IconButton)).iconSize, 28);
        expect(tester.getSize(find.byType(IconButton)), const Size(32, 28));
      },
    );

    testWidgets(
      'error status colors the clear icon and theme can override it',
      (tester) async {
        final token = TThemeData.defaultData();
        for (final status in TInputStatus.values) {
          await tester.pumpWidget(
            wrap(
              TInput(
                initialValue: 'content',
                status: status,
                clearButtonMode: TInputClearButtonMode.always,
              ),
            ),
          );
          expect(
            tester.widget<Icon>(find.byIcon(TIcons.close_circle_filled)).color,
            status == TInputStatus.error
                ? token.errorColor
                : token.textColorPlaceholder,
          );
        }

        await tester.pumpWidget(
          wrap(
            const TInput(
              initialValue: 'invalid',
              status: TInputStatus.error,
              clearButtonMode: TInputClearButtonMode.always,
            ),
            inputTheme: const TInputThemeData(clearIconColor: Colors.purple),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<Icon>(find.byIcon(TIcons.close_circle_filled)).color,
          Colors.purple,
        );
      },
    );

    testWidgets('focused mode only shows clear button while focused', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const TInput(
            initialValue: 'content',
            clearButtonMode: TInputClearButtonMode.focused,
          ),
        ),
      );
      expect(find.byIcon(TIcons.close_circle_filled), findsNothing);

      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(find.byIcon(TIcons.close_circle_filled), findsOneWidget);
    });

    testWidgets('disabled and readOnly clear buttons cannot mutate text', (
      tester,
    ) async {
      for (final input in const [
        TInput(
          initialValue: 'disabled',
          enabled: false,
          clearButtonMode: TInputClearButtonMode.always,
        ),
        TInput(
          initialValue: 'readonly',
          readOnly: true,
          clearButtonMode: TInputClearButtonMode.always,
        ),
      ]) {
        await tester.pumpWidget(wrap(input));
        expect(
          tester.widget<IconButton>(find.byType(IconButton)).onPressed,
          isNull,
        );
      }
    });
  });

  group('TInput TDesign shell', () {
    testWidgets('theme border color remains effective while focused', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const TInput(status: TInputStatus.error),
          inputTheme: const TInputThemeData(borderColor: Colors.purple),
        ),
      );

      Border currentBorder() {
        final shell = tester
            .widgetList<DecoratedBox>(find.byType(DecoratedBox))
            .firstWhere(
              (box) =>
                  box.decoration is BoxDecoration &&
                  (box.decoration as BoxDecoration).border != null,
            );
        return (shell.decoration as BoxDecoration).border! as Border;
      }

      expect(currentBorder().bottom.color, Colors.purple);
      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(currentBorder().bottom.color, Colors.purple);
    });

    testWidgets('standalone field error uses TDesign error token', (
      tester,
    ) async {
      final controller = TFormController();
      await tester.pumpWidget(
        MaterialApp(
          theme: TThemeBuilder.light(TThemeData.defaultData()).copyWith(
            inputDecorationTheme: const InputDecorationTheme(
              errorStyle: TextStyle(
                color: Colors.purple,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          home: Scaffold(
            body: TForm(
              controller: controller,
              child: TFormField<String>(
                name: 'name',
                value: '',
                onChanged: (_) {},
                validator: (_) => 'required',
                builder: (context, value, onChanged, errorText) =>
                    TInput(initialValue: value, onChanged: onChanged),
              ),
            ),
          ),
        ),
      );

      expect(controller.validate(), isFalse);
      await tester.pump();
      final error = tester.widget<Text>(find.text('required'));
      expect(error.style?.color, TThemeData.defaultData().errorColor);
      expect(
        error.style?.fontWeight,
        TThemeData.defaultData().fontBodySmall?.fontWeight,
      );
      expect(
        error.style?.fontSize,
        TThemeData.defaultData().fontBodySmall?.size,
      );
    });

    testWidgets('status colors shell without recoloring input text', (
      tester,
    ) async {
      final token = TThemeData.defaultData();
      await tester.pumpWidget(
        wrap(const TInput(status: TInputStatus.error, initialValue: 'error')),
      );

      expect(field(tester).style?.color, token.textColorPrimary);
      final borderedShell = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .firstWhere(
            (shell) =>
                shell.decoration is BoxDecoration &&
                (shell.decoration as BoxDecoration).border != null,
          );
      final border = (borderedShell.decoration as BoxDecoration).border!;
      expect((border as Border).bottom.color, token.errorColor);

      await tester.pumpWidget(
        wrap(
          const TInput(
            status: TInputStatus.error,
            borderless: true,
            initialValue: 'error',
          ),
        ),
      );

      final shells = tester.widgetList<DecoratedBox>(find.byType(DecoratedBox));
      expect(
        shells.any(
          (shell) =>
              shell.decoration is BoxDecoration &&
              (shell.decoration as BoxDecoration).border == null,
        ),
        isTrue,
      );

      expect(find.byType(InputDecorator), findsNothing);
    });

    testWidgets('rounded single-line input uses a complete outer border', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const TInput(),
          inputTheme: const TInputThemeData(borderRadius: 6),
        ),
      );

      final shell = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .whereType<DecoratedBox>()
          .firstWhere((box) => box.decoration is BoxDecoration);
      final decoration = shell.decoration as BoxDecoration;
      expect(decoration.border, isA<Border>());
      final border = decoration.border! as Border;
      expect(border.top.style, BorderStyle.solid);
      expect(border.right.style, BorderStyle.solid);
      expect(border.bottom.style, BorderStyle.solid);
      expect(border.left.style, BorderStyle.solid);
    });

    testWidgets('maxCharacter uses weighted ASCII and non-ASCII length', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const TInput(maxCharacter: 4, initialValue: 'a中')),
      );

      final formatter = field(tester).inputFormatters!.last;
      expect(
        formatter
            .formatEditUpdate(
              const TextEditingValue(),
              const TextEditingValue(text: 'ab中'),
            )
            .text,
        'ab中',
      );
      expect(
        formatter
            .formatEditUpdate(
              const TextEditingValue(),
              const TextEditingValue(text: 'ab中x'),
            )
            .text,
        'ab中',
      );
    });

    testWidgets('maxCharacter truncates paste and preserves selection', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const TInput(maxCharacter: 4)));

      final formatter = field(tester).inputFormatters!.last;
      final formatted = formatter.formatEditUpdate(
        const TextEditingValue(),
        const TextEditingValue(
          text: 'a中bc',
          selection: TextSelection.collapsed(offset: 4),
        ),
      );

      expect(formatted.text, 'a中b');
      expect(formatted.selection, const TextSelection.collapsed(offset: 3));
    });

    testWidgets('maxCharacter waits for composing to end before truncating', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const TInput(maxCharacter: 2)));

      final formatter = field(tester).inputFormatters!.last;
      const composing = TextEditingValue(
        text: '中文',
        selection: TextSelection.collapsed(offset: 2),
        composing: TextRange(start: 0, end: 2),
      );
      expect(
        formatter.formatEditUpdate(TextEditingValue.empty, composing),
        composing,
      );

      final committed = formatter.formatEditUpdate(
        composing,
        composing.copyWith(composing: TextRange.empty),
      );
      expect(committed.text, '中');
      expect(committed.selection, const TextSelection.collapsed(offset: 1));
    });
  });
}

void inputTokenConsumptionTests() {
  for (final brightness in Brightness.values) {
    for (final custom in [false, true]) {
      testWidgets('token consumption input ${brightness.name} custom=$custom', (
        tester,
      ) async {
        final token = evidenceTokens(brightness, custom: custom);
        for (final enabled in [true, false]) {
          await tester.pumpWidget(
            evidenceHost(
              TInput(
                key: ValueKey(enabled),
                hintText: 'token hint',
                enabled: enabled,
                prefix: const Icon(Icons.add),
                suffix: const Icon(Icons.close),
              ),
              brightness: brightness,
              token: token,
            ),
          );
          await tester.pumpAndSettle();
          final editor = tester.widget<EditableText>(find.byType(EditableText));
          final hint = tester.widget<Text>(find.text('token hint'));
          final scenario = '${brightness.name}/custom=$custom/enabled=$enabled';
          tokenObservation(
            enabled ? 'inputDefaultTextColor' : 'inputDisabledTextColor',
            scenario: scenario,
            actual: editor.style.color,
            expected: enabled
                ? token.textColorPrimary
                : token.textColorDisabled,
          );
          tokenObservation(
            enabled ? 'inputPlaceholderTextColor' : 'inputDisabledTextColor',
            scenario: scenario,
            actual: hint.style?.color,
            expected: enabled
                ? token.textColorPlaceholder
                : token.textColorDisabled,
          );
          if (enabled) {
            tokenObservation(
              'inputPlaceholderTextFont',
              scenario: scenario,
              actual:
                  '${hint.style?.fontSize}/${hint.style!.height! * hint.style!.fontSize!}',
              expected: custom ? '20.0/28.0' : '16.0/24.0',
            );
            tokenObservation(
              'inputPrefixIconColor',
              scenario: scenario,
              actual: IconTheme.of(
                tester.element(find.byIcon(Icons.add)),
              ).color,
              expected: token.textColorPrimary,
            );
            tokenObservation(
              'inputSuffixIconColor',
              scenario: scenario,
              actual: IconTheme.of(
                tester.element(find.byIcon(Icons.close)),
              ).color,
              expected: token.textColorPlaceholder,
            );
            final shell = tester
                .widgetList<DecoratedBox>(
                  find.descendant(
                    of: find.byType(TInput),
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .map((box) => box.decoration)
                .whereType<BoxDecoration>()
                .first;
            tokenObservation(
              'inputBgColor',
              scenario: scenario,
              actual: shell.color,
              expected: token.bgColorContainer,
            );
            tokenObservation(
              'inputBorderColor',
              scenario: scenario,
              actual: (shell.border! as Border).bottom.color,
              expected: token.componentStroke,
              enforce: false,
            );
            final outer = tester
                .widgetList<DecoratedBox>(
                  find.descendant(
                    of: find.byType(TInput),
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .first;
            final padding = outer.child! as Padding;
            tokenObservation(
              'inputVerticalPadding',
              scenario: scenario,
              actual: padding.padding.resolve(TextDirection.ltr).top,
              expected: token.spacer2,
              enforce: !custom,
            );
            tokenObservation(
              'inputVerticalPadding',
              scenario: 'contract/$scenario/standalone-padding',
              actual: padding.padding.resolve(TextDirection.ltr).top,
              expected: 16.0,
            );
          }
        }
        await tester.pumpWidget(
          evidenceHost(
            const TInput(
              hintText: 'overridden',
              initialValue: 'explicit',
              style: TextStyle(color: Colors.lime),
            ),
            brightness: brightness,
            token: token,
            extensions: const [
              TInputThemeData(
                backgroundColor: Colors.cyan,
                hintStyle: TextStyle(color: Colors.purple),
                borderColor: Colors.orange,
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<EditableText>(find.byType(EditableText)).style.color,
          Colors.lime,
        );
        expect(
          tester
              .widget<Text>(find.text('overridden', skipOffstage: false))
              .style
              ?.color,
          Colors.purple,
        );
        final shell = tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: find.byType(TInput),
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((box) => box.decoration)
            .whereType<BoxDecoration>()
            .first;
        expect(shell.color, Colors.cyan);
        expect((shell.border! as Border).bottom.color, Colors.orange);
      });
    }
  }
}
