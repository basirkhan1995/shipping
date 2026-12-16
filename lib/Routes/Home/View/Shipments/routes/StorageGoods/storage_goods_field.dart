import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shipping/Features/Widgets/extensions.dart';
import '../../../../../../Features/Widgets/search_field.dart';
import '../../../../../../Features/Widgets/shimmer.dart';
import '../../../../../../l10n/app_localizations.dart';
import '../../../Settings/Visibility/bloc/settings_visible_bloc.dart';
import 'bloc/storage_items_bloc.dart';
import 'bloc/storage_items_event.dart';
import 'bloc/storage_items_state.dart';
import 'model/storage_items_model.dart';

typedef StorageItemToString = String Function(StorageItemsModel item);
typedef OnStorageItemSelected = void Function(StorageItemsModel? item);

// ─────────────────────────────────────────────────────────────
// Controller (with registry, matching ProductSearchFieldController)
// ─────────────────────────────────────────────────────────────
class StorageItemsFieldController {
  StorageItemsFieldController._();

  _StorageItemsFieldHandle? _handle;

  void _bind(_StorageItemsFieldHandle h) => _handle = h;
  void _unbind(_StorageItemsFieldHandle h) {
    if (identical(_handle, h)) _handle = null;
  }

  void open([StorageItemsModel? item]) => _handle?.open(item);
  void close() => _handle?.close();
  void toggle([StorageItemsModel? item]) =>
      (_handle?.isOpen ?? false) ? close() : open(item);
  bool get isOpen => _handle?.isOpen ?? false;

  static StorageItemsFieldController of<T>() =>
      _Registry._instanceFor<T>(T);

  /// One controller per invoice row / per key.
  static StorageItemsFieldController forKey<T>(Object key) =>
      _Registry._instanceFor<T>(key);
}

class _Registry {
  static final Map<Object, Object> _instances = {};
  static StorageItemsFieldController _instanceFor<T>(Object key) {
    return _instances.putIfAbsent(
      key,
          () => StorageItemsFieldController._(),
    ) as StorageItemsFieldController;
  }
}

abstract class _StorageItemsFieldHandle {
  void open([StorageItemsModel? item]);
  void close();
  bool get isOpen;
}

// ─────────────────────────────────────────────────────────────
// Widget
// ─────────────────────────────────────────────────────────────
class StorageItemsField extends StatefulWidget {
  final TextEditingController controller;
  final StorageItemsBloc? bloc;
  final String? title;
  final String? hintText;
  final bool enabled;
  final FocusNode? focusNode;
  final TextEditingController? headerSearchController;

  /// Mapping & formatting.
  final StorageItemToString itemToString;
  final OnStorageItemSelected? onItemSelected;

  /// Overlay/panel toggles.
  final bool showAllOnFocus;
  final bool openOverlayOnFocus;
  final bool showClearButton;
  final String noResultsText;

  /// Optional external controller for programmatic open/close.
  final StorageItemsFieldController? controllerRef;

  /// view-only (no inline field; overlay driven by controllerRef).
  final bool viewOnly;

  final int? initialItemId;
  final VoidCallback? onSubmit;
  final double? width;
  final EdgeInsetsGeometry? padding;

  const StorageItemsField({
    super.key,
    required this.controller,
    required this.bloc,
    required this.itemToString,
    this.title,
    this.onItemSelected,
    this.hintText,
    this.enabled = true,
    this.focusNode,
    this.headerSearchController,
    this.showAllOnFocus = true,
    this.openOverlayOnFocus = false,
    this.showClearButton = true,
    this.noResultsText = 'No items found',
    this.controllerRef,
    this.viewOnly = false,
    this.initialItemId,
    this.onSubmit,
    this.width,
    this.padding,
  });

  @override
  State<StorageItemsField> createState() => _StorageItemsFieldState();
}

class _StorageItemsFieldState extends State<StorageItemsField>
    implements _StorageItemsFieldHandle {
  int _highlightedIndex = -1;
  OverlayEntry? _overlayEntry;
  List<StorageItemsModel> _suggestions = [];
  StorageItemsModel? _selectedItem;
  StorageItemsModel? _highlightedItem;

  Timer? _debounce;
  Timer? _loadingTimeout;
  late FocusNode _internalFocusNode;
  final FocusNode _keyboardFocusNode = FocusNode(skipTraversal: true);
  final TextEditingController _overlaySearchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isLoading = false;
  bool _isInitializing = false;
  bool _initialLoadDone = false;
  bool _keepOverlayOpen = false;
  String _currentSearchQuery = '';

  bool _syncMain = false;
  bool _syncOverlay = false;
  bool _syncHeader = false;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? _internalFocusNode;

  @override
  bool get isOpen => _overlayEntry != null;

  @override
  void open([StorageItemsModel? item]) {
    if (!mounted) return;
    if (item != null) {
      _highlightedItem = item;
      if (!_suggestions.contains(item)) {
        _suggestions = [item, ..._suggestions];
      }
      _highlightedIndex = _suggestions.indexOf(item);
    }
    _showOverlay();
    _refresh();
  }

  @override
  void close() => _closeOverlay();

  // ── lifecycle ──────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    widget.controllerRef?._bind(this);
    _internalFocusNode = FocusNode();
    _effectiveFocusNode.addListener(_onFocusChange);
    widget.controller.addListener(_onMainChanged);
    _overlaySearchController.addListener(_onOverlayChanged);

    if (widget.headerSearchController != null &&
        widget.headerSearchController != widget.controller) {
      widget.headerSearchController!.addListener(_onHeaderChanged);
      widget.headerSearchController!.text = widget.controller.text;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.viewOnly) return;
      _keyboardFocusNode.requestFocus();
      _initializeFromItemId();
    });
  }

  @override
  void dispose() {
    widget.controllerRef?._unbind(this);
    _effectiveFocusNode.removeListener(_onFocusChange);
    _internalFocusNode.dispose();
    _keyboardFocusNode.dispose();
    widget.controller.removeListener(_onMainChanged);
    _overlaySearchController.removeListener(_onOverlayChanged);
    if (widget.headerSearchController != null &&
        widget.headerSearchController != widget.controller) {
      widget.headerSearchController!.removeListener(_onHeaderChanged);
    }
    _debounce?.cancel();
    _loadingTimeout?.cancel();
    _removeOverlay();
    _scrollController.dispose();
    _overlaySearchController.dispose();
    super.dispose();
  }

  // ── init / sync ────────────────────────────────────────────
  void _initializeFromItemId() {
    if (_isInitializing || _initialLoadDone) return;
    final id = widget.initialItemId;
    if (id == null || id <= 0) return;
    if (widget.controller.text.isNotEmpty) {
      _initialLoadDone = true;
      return;
    }
    _isInitializing = true;
    _setLoading(true);
    // The bloc's Fetch event also handles by-id when input is set to the id.
    // If you later add a dedicated ByIdEvent, swap this for it.
    widget.bloc!.add(FetchStorageItemsEvent(input: '$id'));
  }

  void _onMainChanged() {
    if (_syncOverlay || _syncHeader) return;
    _syncMain = true;
    if (_overlaySearchController.text != widget.controller.text) {
      _overlaySearchController.text = widget.controller.text;
    }
    if (widget.headerSearchController != null &&
        widget.headerSearchController != widget.controller &&
        widget.headerSearchController!.text != widget.controller.text) {
      widget.headerSearchController!.text = widget.controller.text;
    }
    _syncMain = false;
  }

  void _onOverlayChanged() {
    if (_syncMain || _syncHeader) return;
    _syncOverlay = true;
    final t = _overlaySearchController.text;
    if (widget.controller.text != t) widget.controller.text = t;
    if (widget.headerSearchController != null &&
        widget.headerSearchController != widget.controller &&
        widget.headerSearchController!.text != t) {
      widget.headerSearchController!.text = t;
    }
    _triggerSearch(t);
    _syncOverlay = false;
  }

  void _onHeaderChanged() {
    if (_syncMain || _syncOverlay) return;
    _syncHeader = true;
    final t = widget.headerSearchController?.text ?? '';
    if (widget.controller.text != t) widget.controller.text = t;
    if (_overlaySearchController.text != t) _overlaySearchController.text = t;
    if (t != _currentSearchQuery) _triggerSearch(t);
    _syncHeader = false;
  }

  // ── loading / search ───────────────────────────────────────
  void _setLoading(bool v) {
    if (!mounted) return;
    _loadingTimeout?.cancel();
    if (v) {
      _loadingTimeout = Timer(const Duration(seconds: 10), () {
        if (mounted && _isLoading) {
          setState(() => _isLoading = false);
          _loadingTimeout = null;
          _refresh();
        }
      });
    }
    setState(() => _isLoading = v);
    _refresh();
  }

  void _triggerSearch(String query) {
    _debounce?.cancel();
    _loadingTimeout?.cancel();

    if (_selectedItem != null &&
        query != widget.itemToString(_selectedItem!)) {
      setState(() {
        _selectedItem = null;
        _highlightedItem = null;
        _highlightedIndex = -1;
      });
      widget.onItemSelected?.call(null);
    }

    _currentSearchQuery = query;

    if (_effectiveFocusNode.hasFocus || widget.viewOnly) _showOverlay();

    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      if (query != _currentSearchQuery) return;

      _setLoading(true);
      final bloc = widget.bloc!;
      if (query.isEmpty) {
        bloc.add(const FetchStorageItemsEvent());
      } else {
        bloc.add(FetchStorageItemsEvent(input: query));
      }
    });
  }

  // ── focus / overlay lifecycle ──────────────────────────────
  void _onFocusChange() {
    if (!mounted) return;
    if (_effectiveFocusNode.hasFocus) {
      _showOverlay();
    } else if (!_keepOverlayOpen) {
      _closeOverlay(resetFocus: false);
    }
  }

  void _closeOverlay({bool resetFocus = true}) {
    _keepOverlayOpen = false;
    _removeOverlay();
    if (mounted) {
      setState(() {
        _highlightedIndex = -1;
        _highlightedItem = null;
      });
    }
    if (resetFocus && !widget.viewOnly) {
      _effectiveFocusNode.unfocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _keyboardFocusNode.requestFocus();
      });
    }
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _refresh() {
    if (_overlayEntry != null && mounted) _overlayEntry!.markNeedsBuild();
  }

  void _scrollToHighlighted() {
    if (!_scrollController.hasClients || _highlightedIndex < 0) return;
    final viewport = _scrollController.position.viewportDimension;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final cur = _scrollController.offset;
    if (!_scrollController.position.hasContentDimensions) return;
    final total = maxScroll + viewport;
    final h = _suggestions.isNotEmpty ? total / _suggestions.length : 72.0;
    final pos = _highlightedIndex * h;
    final end = pos + h;
    if (pos < cur) {
      _scrollController.animateTo(pos.clamp(0.0, maxScroll),
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut);
    } else if (end > cur + viewport) {
      _scrollController.animateTo(
          (end - viewport).clamp(0.0, maxScroll),
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut);
    }
  }

  // ── selection / clear ──────────────────────────────────────
  void _handleSelect(StorageItemsModel item) {
    final txt = widget.itemToString(item);
    _syncMain = _syncOverlay = _syncHeader = true;
    widget.controller.text = txt;
    _overlaySearchController.text = txt;
    if (widget.headerSearchController != null &&
        widget.headerSearchController != widget.controller) {
      widget.headerSearchController!.text = txt;
    }
    _syncMain = _syncOverlay = _syncHeader = false;

    setState(() {
      _selectedItem = item;
      _highlightedItem = item;
      final i = _suggestions.indexWhere((e) => widget.itemToString(e) == txt);
      if (i >= 0) _highlightedIndex = i;
    });

    widget.onItemSelected?.call(item);

    if (!widget.viewOnly) {
      _closeOverlay();
      widget.onSubmit?.call();
    }
  }

  Widget? _suffix() {
    if (!widget.showClearButton || widget.controller.text.isEmpty) return null;
    return IconButton(
      constraints: const BoxConstraints(),
      splashRadius: 2,
      icon: Icon(Icons.clear,
          size: 16, color: Theme.of(context).colorScheme.secondary),
      onPressed: () {
        _syncMain = _syncOverlay = _syncHeader = true;
        widget.controller.clear();
        _overlaySearchController.clear();
        if (widget.headerSearchController != null &&
            widget.headerSearchController != widget.controller) {
          widget.headerSearchController!.clear();
        }
        _syncMain = _syncOverlay = _syncHeader = false;
        _debounce?.cancel();
        _loadingTimeout?.cancel();
        if (mounted) {
          setState(() {
            _suggestions = [];
            _selectedItem = null;
            _highlightedItem = null;
            _highlightedIndex = -1;
            _isLoading = false;
            _currentSearchQuery = '';
            _initialLoadDone = false;
          });
        }
        widget.onItemSelected?.call(null);
        _closeOverlay();
      },
    );
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    if (event.logicalKey == LogicalKeyboardKey.escape) {
      if (_overlayEntry != null) _closeOverlay();
      return KeyEventResult.handled;
    }
    if (_overlayEntry == null) {
      if (event.logicalKey == LogicalKeyboardKey.enter) {
        widget.onSubmit?.call();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      if (_suggestions.isNotEmpty && mounted) {
        setState(() {
          _highlightedIndex = (_highlightedIndex + 1) % _suggestions.length;
          _highlightedItem = _suggestions[_highlightedIndex];
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _scrollToHighlighted();
        });
        _refresh();
      }
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      if (_suggestions.isNotEmpty && mounted) {
        setState(() {
          _highlightedIndex =
              (_highlightedIndex - 1 + _suggestions.length) %
                  _suggestions.length;
          _highlightedItem = _suggestions[_highlightedIndex];
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _scrollToHighlighted();
        });
        _refresh();
      }
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter) {
      if (_highlightedIndex >= 0 && _highlightedIndex < _suggestions.length) {
        _handleSelect(_suggestions[_highlightedIndex]);
      } else if (_suggestions.isNotEmpty) {
        _handleSelect(_suggestions.first);
      } else {
        _closeOverlay();
        widget.onSubmit?.call();
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  // ── bloc listener (StorageItemsBloc) ───────────────────────
  void _onBlocState(BuildContext context, StorageItemsState state) {
    if (state is! StorageItemsLoading &&
        state is! StorageItemsLoaded &&
        state is! StorageItemsError) {
      return;
    }

    _loadingTimeout?.cancel();

    final loading = state is StorageItemsLoading;
    final items = state is StorageItemsLoaded
        ? state.items
        : state is StorageItemsLoading
        ? state.previous
        : _suggestions;

    if (!mounted) return;

    setState(() {
      if (items.isNotEmpty || _suggestions.isEmpty) {
        _suggestions = items;
      }
      _isLoading = loading;

      if (!loading) {
        if (_isInitializing && items.isNotEmpty && !_initialLoadDone) {
          final it = items.first;
          final txt = widget.itemToString(it);
          _syncMain = _syncOverlay = _syncHeader = true;
          widget.controller.text = txt;
          _overlaySearchController.text = txt;
          if (widget.headerSearchController != null &&
              widget.headerSearchController != widget.controller) {
            widget.headerSearchController!.text = txt;
          }
          _syncMain = _syncOverlay = _syncHeader = false;

          _selectedItem = it;
          _highlightedItem = it;
          _highlightedIndex = 0;
          widget.onItemSelected?.call(it);
          _initialLoadDone = true;
          _isInitializing = false;
        } else if (items.isNotEmpty && _highlightedIndex >= items.length) {
          _highlightedIndex = items.length - 1;
          _highlightedItem = items[_highlightedIndex];
        } else if (items.isEmpty) {
          _highlightedIndex = -1;
          _highlightedItem = null;
        } else if (_highlightedIndex >= 0 &&
            _highlightedIndex < items.length) {
          _highlightedItem = items[_highlightedIndex];
        } else if (items.isNotEmpty) {
          _highlightedIndex = 0;
          _highlightedItem = items[0];
        }

        if (_selectedItem != null && items.isNotEmpty) {
          final i = items.indexWhere((e) =>
          widget.itemToString(e) ==
              widget.itemToString(_selectedItem!));
          if (i >= 0) {
            _highlightedIndex = i;
            _highlightedItem = items[i];
          }
        }
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _refresh();
      if (_suggestions.isNotEmpty && _highlightedIndex >= 0) {
        _scrollToHighlighted();
      }
    });

    if (widget.viewOnly) return;
    if (_effectiveFocusNode.hasFocus && _keepOverlayOpen) {
      _showOverlay();
    }
  }

  // ── overlay ────────────────────────────────────────────────
  void _showOverlay() {
    if (!mounted) return;

    if (_suggestions.isEmpty && !_isLoading) {
      _isLoading = true;
      _refresh();

      widget.bloc!.add(const FetchStorageItemsEvent());
    }

    if (_overlayEntry != null) {
      _refresh();
      return;
    }

    final overlayBox =
    Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlayBox == null) return;

    final sw = MediaQuery.of(context).size.width;
    final sh = MediaQuery.of(context).size.height;
    final panelW = (sw * 0.85).clamp(800.0, 1400.0);
    final panelH = (sh * 0.93).clamp(500.0, 900.0);

    final tr = AppLocalizations.of(context)!;
    final headerStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: .2,
      color: Theme.of(context).colorScheme.outline,
    );

    _keepOverlayOpen = true;
    context.read<SettingsVisibleBloc>().state;

    _overlayEntry = OverlayEntry(
      builder: (_) => Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: () => _closeOverlay(),
                behavior: HitTestBehavior.opaque,
                child: Container(color: Colors.black.withValues(alpha: .3)),
              ),
            ),
            Center(
              child: Container(
                width: panelW,
                height: panelH,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 5,
                      color: Theme.of(context).colorScheme.primary,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    color: Theme.of(context).colorScheme.surface,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── LEFT: list ───────────────────────────
                      Flexible(
                        flex: 4,
                        child: Container(
                          margin: const EdgeInsets.all(8),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(3.0),
                                child: Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.clear),
                                      padding: EdgeInsets.zero,
                                      visualDensity: const VisualDensity(
                                          horizontal: -3, vertical: -3),
                                      onPressed: _closeOverlay,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      tr.storageItems.toUpperCase(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: .3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 8.0),
                                child: ReusableSearchBar(
                                  controller: _overlaySearchController,
                                  autofocus: true,
                                  onSubmitted: (_) {
                                    if (_highlightedIndex >= 0 &&
                                        _highlightedIndex <
                                            _suggestions.length) {
                                      _handleSelect(
                                          _suggestions[_highlightedIndex]);
                                    } else if (_suggestions.isNotEmpty) {
                                      _handleSelect(_suggestions.first);
                                    }
                                  },
                                  onChanged: (_) {},
                                ),
                              ),
                              // ── column header ──────────────
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 1),
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .surfaceContainer,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(tr.itemDescription,
                                          style: headerStyle),
                                    ),
                                    SizedBox(
                                      width: 150,
                                      child: Text(tr.customer,
                                          style: headerStyle),
                                    ),
                                    SizedBox(
                                      width: 120,
                                      child: Text(tr.storage,
                                          style: headerStyle),
                                    ),
                                    SizedBox(
                                      width: 60,
                                      child: Text(tr.qty,
                                          textAlign: TextAlign.center,
                                          style: headerStyle),
                                    ),
                                    SizedBox(
                                      width: 60,
                                      child: Text(tr.unit,
                                          textAlign: TextAlign.center,
                                          style: headerStyle),
                                    ),
                                    SizedBox(
                                      width: 80,
                                      child: Text(tr.weight,
                                          textAlign: TextAlign.end,
                                          style: headerStyle),
                                    ),
                                    SizedBox(
                                      width: 80,
                                      child: Text(tr.cbm,
                                          textAlign: TextAlign.end,
                                          style: headerStyle),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: _isLoading
                                    ? Center(
                                    child: UniversalShimmer.dataList(
                                        itemCount: 11,
                                        numberOfColumns: 6))
                                    : _suggestions.isEmpty
                                    ? _emptyState(tr)
                                    : ListView.builder(
                                  controller: _scrollController,
                                  padding: const EdgeInsets
                                      .symmetric(vertical: 8),
                                  itemCount: _suggestions.length,
                                  itemBuilder: (_, i) {
                                    final item = _suggestions[i];
                                    final isHi =
                                        i == _highlightedIndex;
                                    final isRtl = Directionality.of(
                                        context) ==
                                        TextDirection.rtl;
                                    return Container(
                                      padding:
                                      const EdgeInsets
                                          .symmetric(
                                          horizontal: 12,
                                          vertical: 8),
                                      decoration: BoxDecoration(
                                        color: isHi
                                            ? Theme.of(context)
                                            .colorScheme
                                            .primary
                                            .withValues(
                                            alpha: .08)
                                            : Colors.transparent,
                                        border: Border(
                                          bottom: BorderSide(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .outline
                                                .withValues(
                                                alpha: 0.2),
                                            width: 0.5,
                                          ),
                                          left: isHi && !isRtl
                                              ? BorderSide(
                                              color: Theme.of(
                                                  context)
                                                  .colorScheme
                                                  .primary,
                                              width: 3)
                                              : BorderSide.none,
                                          right: isHi && isRtl
                                              ? BorderSide(
                                              color: Theme.of(
                                                  context)
                                                  .colorScheme
                                                  .primary,
                                              width: 3)
                                              : BorderSide.none,
                                        ),
                                      ),
                                      child: InkWell(
                                        onTap: () =>
                                            _handleSelect(item),
                                        onHover: (h) {
                                          if (h && mounted) {
                                            setState(() {
                                              _highlightedIndex = i;
                                              _highlightedItem =
                                                  item;
                                            });
                                            _refresh();
                                          }
                                        },
                                        child: _row(item),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // ── RIGHT: details ──────────────────────
                      if (_highlightedItem != null && !_isLoading)
                        Container(
                          width: 350,
                          height: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: Colors.transparent,
                          ),
                          child: _details(_highlightedItem!),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  Widget _emptyState(AppLocalizations tr) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _currentSearchQuery.isEmpty
                ? Icons.inventory_2_outlined
                : Icons.search_off_rounded,
            size: 68,
            color:
            Theme.of(context).colorScheme.outline.withValues(alpha: .5),
          ),
          const SizedBox(height: 12),
          Text(
            _currentSearchQuery.isEmpty
                ? 'Search storage items'
                : widget.noResultsText,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        ],
      ),
    ),
  );

  // ── row ───────────────────────────────────────────────────
  Widget _row(StorageItemsModel s) {
    return Row(
      children: [
        Expanded(
          child: Text(
            s.itemName ?? '',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(
          width: 150,
          child: Text(s.fullName ?? '',
              style:
              const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
        SizedBox(
          width: 120,
          child: Text(s.stgName ?? '',
              style: const TextStyle(fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
        SizedBox(
          width: 60,
          child: Text('${s.itemQty ?? 0}',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: _qtyColor(s.itemQty))),
        ),
        SizedBox(
          width: 60,
          child: Text(s.itemUnit ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13)),
        ),
        SizedBox(
          width: 80,
          child: Text(s.totalWeight ?? '0',
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        SizedBox(
          width: 80,
          child: Text(s.totalCbm ?? '0',
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  Color _qtyColor(int? qty) {
    final q = qty ?? 0;
    if (q <= 0) return Colors.red;
    if (q < 10) return Colors.orange;
    return Colors.green;
  }

  Widget _totalsCard(Map<String, double> totals) {
    final tr = AppLocalizations.of(context)!;
    final count = totals['count']!.toInt();
    final qty = totals['qty']!;
    final weight = totals['weight']!;
    final cbm = totals['cbm']!;
    final avg = totals['avg']!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).colorScheme.primary),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.surfaceContainerHigh.withValues(alpha: .9),
            blurRadius: 1,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(5.0),
            child: Row(
              children: [
                Icon(Icons.functions,
                    size: 23, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 6),
                Text(
                  '${tr.totals} ($count ${tr.noItems})',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          _detailRow(Icons.inventory_2_outlined, tr.totalQty, qty.toAmountInt()),
          _detailRow(Icons.line_weight, tr.totalWeight, weight.toAmount(), unit: 'KG'),
          _detailRow(Icons.compress, tr.totalCbm, cbm.toAmount(decimal: 3), unit: 'CBM'),
          _detailRow(Icons.balance, tr.weightAvg, avg.toAmount(), isLast: true, unit: 'KG'),
        ],
      ),
    );
  }

  // ── right-side detail panel ────────────────────────────────
  Widget _details(StorageItemsModel s) {
    final tr = AppLocalizations.of(context)!;
    final totals = _computeTotals(_suggestions);
    double _parsePrice(String? v) => double.tryParse((v ?? '').trim()) ?? 0;
    double totalWA = s.totalWeight.toDoubleAmount() / s.totalCbm.toDoubleAmount();
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.itemName ?? '',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          const SizedBox(height: 8),
          _card(tr.receiptDetails, [
            _detailRow(Icons.tag, tr.receiptNo, '${s.receivingNo ?? '-'}'),
            _detailRow(Icons.tag, tr.itemId, '${s.itemId ?? '-'}'),
            _detailRow(Icons.qr_code_2, tr.referralCode, s.customerCode ?? '-'),
            _detailRow(Icons.person_outline, tr.customer, s.fullName ?? '-'),
            _detailRow(Icons.warehouse_outlined, tr.storage, s.stgName ?? '-', isLast: true),
          ]),
          const SizedBox(height: 8),
          _card(tr.specification, [
            _detailRow(Icons.inventory_2_outlined, tr.qty, '${s.itemQty ?? 0} ${s.itemUnit ?? ''}'),
            _detailRow(Icons.inventory_2_outlined, tr.qtyPcs, '${s.itemQtyPerPiece ?? 0}'),
            _detailRow(Icons.scale_outlined, tr.unitWeight, s.itemWeight ?? '0', unit: 'KG'),
            _detailRow(Icons.line_weight, tr.totalWeight, s.totalWeight ?? '0', unit: 'KG'),
            _detailRow(Icons.line_weight, tr.weightAverage, totalWA.toAmount(decimal: 2), unit: 'KG'),
            _detailRow(Icons.view_in_ar_outlined, tr.unitCbm, s.unitCbm ?? '0', unit: 'CBM'),
            _detailRow(Icons.compress, tr.totalCbm, s.totalCbm ?? '0', isLast: true, unit: 'CBM'),
            if (_parsePrice(s.shiCBMPrice) > 0)
              _detailRow(Icons.monetization_on_rounded, tr.rate, s.shiCBMPrice!, isLast: true, unit: 'CBM'),
            if (_parsePrice(s.shiWeightPrice) > 0)
            _detailRow(Icons.monetization_on_rounded, tr.rate, s.shiWeightPrice!, isLast: true, unit: 'KG'),
          ]),
          const SizedBox(height: 8),
          _totalsCard(totals),
        ],
      ),
    );
  }

  // ── totals across all suggestions ──────────────────────────
  Map<String, double> _computeTotals(List<StorageItemsModel> items) {
    double totalQty = 0;
    double totalWeight = 0;
    double totalCbm = 0;

    for (final s in items) {
      totalQty += (s.itemQty ?? 0);
      totalWeight += double.tryParse(s.totalWeight ?? '0') ?? 0;
      totalCbm += double.tryParse(s.totalCbm ?? '0') ?? 0;
    }

    final avgWeightPerCbm = totalCbm > 0 ? totalWeight / totalCbm : 0.0;

    return {
      'count': items.length.toDouble(),
      'qty': totalQty,
      'weight': totalWeight,
      'cbm': totalCbm,
      'avg': avgWeightPerCbm,
    };
  }

  Widget _detailRow(IconData icon, String label, String value,
      {bool isLast = false, String? unit}) {
    final c = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 0.5, horizontal: 4),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
          bottom: BorderSide(width: 1, color: c.surfaceContainerHighest),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: Icon(icon, size: 18, color: c.primary),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 120,
            child: Text(label,
                style: TextStyle(fontSize: 13, color: c.outline)),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (unit != null && unit.isNotEmpty) ...[
                  Text(
                    unit,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: c.outline,
                    ),
                  ),
                  const SizedBox(width: 3),
                ],
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(String title, List<Widget> children) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: .2),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.outline.withValues(alpha: .5),
            blurRadius: 0.1,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 5),
            child: Row(
              spacing: 3,
              children: [
                Icon(Icons.storage_rounded,
                    size: 20, color: theme.colorScheme.primary),
                Text(title,
                    style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: theme.colorScheme.primary)),
              ],
            ),
          ),
          const SizedBox(height: 5),
          ...children,
        ],
      ),
    );
  }

  // ── build ─────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    if (widget.viewOnly) {
      return widget.bloc != null
          ? BlocListener<StorageItemsBloc, StorageItemsState>(
        bloc: widget.bloc,
        listener: _onBlocState,
        child: const SizedBox.shrink(),
      )
          : const SizedBox.shrink();
    }

    final c = Theme.of(context).colorScheme;

    return Padding(
      padding: widget.padding ?? const EdgeInsets.symmetric(vertical: 4),
      child: SizedBox(
        width: widget.width ?? double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.title != null && widget.title!.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(left: 2, right: 2, bottom: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 1,
                  children: [
                    Text(
                      widget.title!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: c.onSurfaceVariant.withValues(alpha: .8),
                      ),
                    ),
                    Text(" *", style: TextStyle(color: Colors.red.shade900)),
                  ],
                ),
              ),
            ],
            Focus(
              focusNode: _keyboardFocusNode,
              onKeyEvent: _onKey,
              child: TextFormField(
                focusNode: _effectiveFocusNode,
                enabled: widget.enabled,
                controller: widget.controller,
                style: TextStyle(fontSize: 14, color: c.onSurface),
                onTap: _showOverlay,
                onChanged: (v) {
                  if (_syncOverlay || _syncHeader) return;
                  if (mounted) setState(() => _highlightedIndex = -1);
                  if (_selectedItem != null &&
                      v != widget.itemToString(_selectedItem!)) {
                    setState(() {
                      _selectedItem = null;
                      _highlightedItem = null;
                    });
                    widget.onItemSelected?.call(null);
                  }
                  if (_overlaySearchController.text != v) {
                    _overlaySearchController.text = v;
                  }
                  if (widget.headerSearchController != null &&
                      widget.headerSearchController != widget.controller &&
                      widget.headerSearchController!.text != v) {
                    widget.headerSearchController!.text = v;
                  }
                  _triggerSearch(v);
                },
                onFieldSubmitted: (_) {
                  if (_suggestions.isEmpty) {
                    _closeOverlay();
                    widget.onSubmit?.call();
                  } else if (_highlightedIndex >= 0 &&
                      _highlightedIndex < _suggestions.length) {
                    _handleSelect(_suggestions[_highlightedIndex]);
                  } else if (_suggestions.isNotEmpty) {
                    _handleSelect(_suggestions.first);
                  }
                },
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  hintStyle: TextStyle(color: c.onSurfaceVariant),
                  prefixIconConstraints:
                  const BoxConstraints(minWidth: 36, minHeight: 36),
                  suffixIcon: _suffix(),
                  suffixIconConstraints:
                  const BoxConstraints(minWidth: 36, minHeight: 36),
                  isDense: true,
                  filled: true,
                  fillColor: c.surfaceContainerLowest,
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(3),
                    borderSide: BorderSide(color: c.outlineVariant, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(3),
                    borderSide: BorderSide(color: c.primary, width: 1.4),
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(3),
                    borderSide: BorderSide(color: c.outlineVariant),
                  ),
                ),
              ),
            ),
            if (widget.bloc != null)
              BlocListener<StorageItemsBloc, StorageItemsState>(
                bloc: widget.bloc,
                listener: _onBlocState,
                child: const SizedBox.shrink(),
              ),
          ],
        ),
      ),
    );
  }
}