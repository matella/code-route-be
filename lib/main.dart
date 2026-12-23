import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'data/progress_repository.dart';
import 'data/question_repository.dart';
import 'l10n/app_strings.dart';
import 'state/app_state.dart';
import 'ui/navigation/web_url_sync.dart';
import 'ui/screens/app_shell.dart';
import 'ui/theme/app_theme.dart';
import 'ui/theme/platform_adaptive.dart';
import 'ui/widgets/locale_segmented_pill.dart';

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
  static const _CodeRouteRouteInformationParser _routeInformationParser =
      _CodeRouteRouteInformationParser();

  late AppState _appState;
  late bool _ownsAppState;
  late final _CodeRouteRouterDelegate _routerDelegate;

  @override
  void initState() {
    super.initState();
    _attachAppState(widget.appState);
    _routerDelegate = _CodeRouteRouterDelegate(appState: _appState);
  }

  @override
  void didUpdateWidget(covariant CodeRouteApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appState != widget.appState) {
      if (_ownsAppState) {
        _appState.dispose();
      }
      _attachAppState(widget.appState);
      _routerDelegate.updateAppState(_appState);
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
    _routerDelegate.dispose();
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
        return MaterialApp.router(
          title: strings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _appState.themeMode,
          routeInformationParser: _routeInformationParser,
          routerDelegate: _routerDelegate,
        );
      },
    );
  }
}

class _CodeRouteRouteInformationParser extends RouteInformationParser<int> {
  const _CodeRouteRouteInformationParser();

  @override
  Future<int> parseRouteInformation(RouteInformation routeInformation) {
    final String rawRoute = routeInformation.uri.fragment.isNotEmpty
        ? routeInformation.uri.fragment
        : routeInformation.uri.path;
    return SynchronousFuture<int>(WebUrlSync.indexFromHash(rawRoute));
  }

  @override
  RouteInformation restoreRouteInformation(int configuration) {
    return RouteInformation(
      uri: Uri(path: WebUrlSync.routePathForIndex(configuration)),
    );
  }
}

class _CodeRouteRouterDelegate extends RouterDelegate<int>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<int> {
  _CodeRouteRouterDelegate({required AppState appState})
    : _appState = appState,
      _isLoaded = appState.isLoaded {
    _appState.addListener(_handleAppStateChanged);
  }

  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  AppState _appState;
  bool _isLoaded;
  int _selectedIndex = 0;

  void updateAppState(AppState next) {
    if (identical(next, _appState)) {
      return;
    }
    _appState.removeListener(_handleAppStateChanged);
    _appState = next;
    _isLoaded = next.isLoaded;
    _appState.addListener(_handleAppStateChanged);
    notifyListeners();
  }

  void _handleAppStateChanged() {
    if (_appState.isLoaded != _isLoaded) {
      _isLoaded = _appState.isLoaded;
      notifyListeners();
    }
  }

  @override
  int get currentConfiguration => _selectedIndex;

  void selectTab(int index) {
    if (index < 0 || index > 4 || index == _selectedIndex) {
      return;
    }
    _selectedIndex = index;
    notifyListeners();
  }

  @override
  Future<void> setNewRoutePath(int configuration) {
    final clamped = (configuration >= 0 && configuration <= 4)
        ? configuration
        : 0;
    final nav = navigatorKey.currentState;
    if (nav != null && nav.canPop()) {
      nav.popUntil((route) => route.isFirst);
    }
    if (_selectedIndex != clamped) {
      _selectedIndex = clamped;
      notifyListeners();
    }
    return SynchronousFuture<void>(null);
  }

  @override
  Widget build(BuildContext context) {
    final Page<void> rootPage = _appState.isLoaded
        ? MaterialPage<void>(
            key: const ValueKey<String>('app_shell'),
            child: AppShell(
              appState: _appState,
              selectedIndex: _selectedIndex,
              onSelectedIndexChanged: selectTab,
              syncUrlHash: false,
            ),
          )
        : MaterialPage<void>(
            key: const ValueKey<String>('loading'),
            child: _BelgianRoadLoadingScreen(strings: _appState.strings),
          );

    return Navigator(
      key: navigatorKey,
      pages: <Page<void>>[rootPage],
      onDidRemovePage: (Page<Object?> page) {},
    );
  }

  @override
  void dispose() {
    _appState.removeListener(_handleAppStateChanged);
    super.dispose();
  }
}

class _BelgianRoadLoadingScreen extends StatelessWidget {
  const _BelgianRoadLoadingScreen({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Scaffold(
      backgroundColor: colors.canvas,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppTheme.belgianBlue.withValues(alpha: 0.28),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const AppBrandIcon(size: 76, borderRadius: 20),
              ),
              const SizedBox(height: 18),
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
              PlatformAdaptive.loadingIndicator(
                context,
                color: colors.primaryAccent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
