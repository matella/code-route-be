import 'package:flutter/material.dart';

import 'data/progress_repository.dart';
import 'data/question_repository.dart';
import 'l10n/app_strings.dart';
import 'state/app_state.dart';
import 'ui/screens/app_shell.dart';
import 'ui/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CodeRouteApp());
}

class CodeRouteApp extends StatefulWidget {
  const CodeRouteApp({super.key, this.appState});

  final AppState? appState;

  @override
  State<CodeRouteApp> createState() => _CodeRouteAppState();
}

class _CodeRouteAppState extends State<CodeRouteApp> {
  late AppState _appState;
  late bool _ownsAppState;

  @override
  void initState() {
    super.initState();
    _attachAppState(widget.appState);
  }

  @override
  void didUpdateWidget(covariant CodeRouteApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appState != widget.appState) {
      if (_ownsAppState) {
        _appState.dispose();
      }
      _attachAppState(widget.appState);
    }
  }

  void _attachAppState(AppState? externalState) {
    if (externalState != null) {
      _appState = externalState;
      _ownsAppState = false;
    } else {
      _appState = AppState(
        questionRepository: QuestionRepository(),
        progressRepository: ProgressRepository(),
      );
      _ownsAppState = true;
    }
    if (!_appState.isLoaded) {
      _appState.init();
    }
  }

  @override
  void dispose() {
    if (_ownsAppState) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appState,
      builder: (context, _) {
        final strings = _appState.strings;
        return MaterialApp(
          title: strings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          home: _appState.isLoaded
              ? AppShell(appState: _appState)
              : _BelgianRoadLoadingScreen(strings: strings),
        );
      },
    );
  }
}

class _BelgianRoadLoadingScreen extends StatelessWidget {
  const _BelgianRoadLoadingScreen({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceBg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppTheme.belgianBlue,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppTheme.belgianBlue.withValues(alpha: 0.28),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Text(
                  'B',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.0,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                strings.appName,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                strings.appTagline,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: AppTheme.belgianBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
