import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wallos_mobile/core/l10n/app_strings.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
import 'package:wallos_mobile/features/wallos/data/icon_search_service.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_controller.dart';

class IconSearchSheet extends StatefulWidget {
  const IconSearchSheet({
    required this.service,
    this.controller,
    this.initialQuery = '',
    this.initialSource = IconSearchSource.all,
    super.key,
  });

  final WallosIconSearchService service;
  final WallosController? controller;
  final String initialQuery;
  final IconSearchSource initialSource;

  @override
  State<IconSearchSheet> createState() => _IconSearchSheetState();
}

enum _SheetIconSource { all, selfhst, dashboardIcons, web, google }

class _IconSearchSheetState extends State<IconSearchSheet> {
  late final TextEditingController _queryCtrl;
  late _SheetIconSource _source;
  List<WallosIconCandidate> _results = const <WallosIconCandidate>[];
  bool _loading = false;
  bool _searched = false;

  @override
  void initState() {
    super.initState();
    _queryCtrl = TextEditingController(text: widget.initialQuery);
    _source = switch (widget.initialSource) {
      IconSearchSource.selfhst => _SheetIconSource.selfhst,
      IconSearchSource.dashboardIcons => _SheetIconSource.dashboardIcons,
      IconSearchSource.all => _SheetIconSource.all,
    };
    if (widget.initialQuery.trim().isNotEmpty) {
      unawaited(_runSearch());
    }
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  Future<void> _runSearch() async {
    final q = _queryCtrl.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _loading = true;
      _searched = true;
    });

    List<WallosIconCandidate> found = const <WallosIconCandidate>[];
    try {
      if (_source == _SheetIconSource.web && widget.controller != null) {
        found = await widget.controller!.searchServerLogos(
          query: q,
          source: 'web',
        );
      } else if (_source == _SheetIconSource.google &&
          widget.controller != null) {
        found = await widget.controller!.searchServerLogos(
          query: q,
          source: 'google',
        );
      } else {
        final svcSource = switch (_source) {
          _SheetIconSource.selfhst => IconSearchSource.selfhst,
          _SheetIconSource.dashboardIcons => IconSearchSource.dashboardIcons,
          _ => IconSearchSource.all,
        };
        found = await widget.service.search(q, source: svcSource);
      }
    } catch (_) {
      found = const <WallosIconCandidate>[];
    }

    if (!mounted) return;
    setState(() {
      _results = found;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    final l = context.l10n;
    final hasServer = widget.controller != null;
    final hasGoogle = widget.controller?.googleLogoSearchConfigured ?? false;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 18,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l.iconFinderTitle,
                style: TextStyle(
                  color: w.text,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l.iconFinderSubtitle,
                style: TextStyle(color: w.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _queryCtrl,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => unawaited(_runSearch()),
                      decoration: InputDecoration(
                        hintText: l.iconSearchHint,
                        prefixIcon: const Icon(Icons.search, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _loading ? null : _runSearch,
                    child: Text(l.searchButton),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: <Widget>[
                  ChoiceChip(
                    label: Text(l.all),
                    selected: _source == _SheetIconSource.all,
                    onSelected: (_) {
                      setState(() => _source = _SheetIconSource.all);
                      if (_queryCtrl.text.trim().isNotEmpty) {
                        unawaited(_runSearch());
                      }
                    },
                  ),
                  ChoiceChip(
                    label: const Text('selfh.st'),
                    selected: _source == _SheetIconSource.selfhst,
                    onSelected: (_) {
                      setState(() => _source = _SheetIconSource.selfhst);
                      if (_queryCtrl.text.trim().isNotEmpty) {
                        unawaited(_runSearch());
                      }
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Dashboard Icons'),
                    selected: _source == _SheetIconSource.dashboardIcons,
                    onSelected: (_) {
                      setState(() => _source = _SheetIconSource.dashboardIcons);
                      if (_queryCtrl.text.trim().isNotEmpty) {
                        unawaited(_runSearch());
                      }
                    },
                  ),
                  if (hasServer)
                    ChoiceChip(
                      label: const Text('Web (DDG/Brave)'),
                      selected: _source == _SheetIconSource.web,
                      onSelected: (_) {
                        setState(() => _source = _SheetIconSource.web);
                        if (_queryCtrl.text.trim().isNotEmpty) {
                          unawaited(_runSearch());
                        }
                      },
                    ),
                  if (hasGoogle)
                    ChoiceChip(
                      label: const Text('Google (SerpAPI)'),
                      selected: _source == _SheetIconSource.google,
                      onSelected: (_) {
                        setState(() => _source = _SheetIconSource.google);
                        if (_queryCtrl.text.trim().isNotEmpty) {
                          unawaited(_runSearch());
                        }
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_results.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Text(
                    _searched ? l.iconSearchNoResults : l.iconSearchEmptyPrompt,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: w.textMuted, fontSize: 13),
                  ),
                )
              else
                Flexible(
                  child: GridView.builder(
                    shrinkWrap: true,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 0.78,
                        ),
                    itemCount: _results.length,
                    itemBuilder: (BuildContext context, int index) {
                      final item = _results[index];
                      return Material(
                        color: w.surfaceHover,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: w.boxBorder),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(item.url),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Image.network(
                                      item.url,
                                      fit: BoxFit.contain,
                                      errorBuilder:
                                          (
                                            BuildContext ctx,
                                            Object err,
                                            StackTrace? st,
                                          ) => Icon(
                                            Icons.broken_image_outlined,
                                            color: w.textMuted,
                                          ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: w.text,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  item.source,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: w.textMuted,
                                    fontSize: 9,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
