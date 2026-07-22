import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../models/weather_location.dart';

class WeatherSearchBar extends StatefulWidget {
  const WeatherSearchBar({
    required this.controller,
    required this.isSearching,
    required this.results,
    required this.onChanged,
    required this.onSearch,
    required this.onClear,
    required this.onUseCurrentLocation,
    required this.onLocationSelected,
    this.errorMessage,
    super.key,
  });

  final TextEditingController controller;
  final bool isSearching;
  final List<WeatherLocation> results;
  final String? errorMessage;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSearch;
  final VoidCallback onClear;
  final VoidCallback onUseCurrentLocation;
  final ValueChanged<WeatherLocation> onLocationSelected;

  @override
  State<WeatherSearchBar> createState() => _WeatherSearchBarState();
}

class _WeatherSearchBarState extends State<WeatherSearchBar> {
  final MenuController _menuController = MenuController();
  final FocusNode _focusNode = FocusNode();

  @override
  void didUpdateWidget(covariant WeatherSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncMenu();
  }

  void _syncMenu() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (widget.results.isNotEmpty) {
        if (!_menuController.isOpen) {
          _menuController.open();
        }
      } else if (_menuController.isOpen) {
        _menuController.close();
      }
    });
  }

  void _selectLocation(WeatherLocation location) {
    _menuController.close();
    _focusNode.unfocus();
    widget.onLocationSelected(location);
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: MenuAnchor(
                controller: _menuController,
                childFocusNode: _focusNode,
                alignmentOffset: const Offset(0, 6),
                crossAxisUnconstrained: false,
                useRootOverlay: true,
                animated: true,
                style: MenuStyle(
                  backgroundColor: WidgetStatePropertyAll(
                    colors.surfaceContainerLowest,
                  ),
                  elevation: const WidgetStatePropertyAll(8),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(color: colors.outlineVariant),
                    ),
                  ),
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(vertical: 6),
                  ),
                ),
                menuChildren: [
                  for (var index = 0; index < widget.results.length; index++)
                    _LocationMenuItem(
                      key: Key('weather_location_result_$index'),
                      location: widget.results[index],
                      onPressed: () => _selectLocation(widget.results[index]),
                    ),
                ],
                builder: (context, menuController, child) {
                  return TextField(
                    key: const Key('weather_search_input'),
                    controller: widget.controller,
                    focusNode: _focusNode,
                    textInputAction: TextInputAction.search,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.addressCity],
                    onChanged: widget.onChanged,
                    onSubmitted: widget.onSearch,
                    decoration: InputDecoration(
                      hintText: 'Search city or location',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: colors.primary,
                      ),
                      suffixIconConstraints: const BoxConstraints(
                        minHeight: 48,
                      ),
                      suffixIcon: widget.isSearching
                          ? const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 15),
                              child: SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                ),
                              ),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (widget.controller.text.isNotEmpty)
                                  IconButton(
                                    key: const Key('weather_clear_search'),
                                    tooltip: 'Clear search',
                                    onPressed: widget.onClear,
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                                IconButton(
                                  key: const Key('weather_search_button'),
                                  tooltip: 'Search location',
                                  onPressed: () =>
                                      widget.onSearch(widget.controller.text),
                                  icon: const Icon(Icons.arrow_forward_rounded),
                                ),
                              ],
                            ),
                      filled: true,
                      fillColor: colors.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(color: colors.outlineVariant),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(
                          color: colors.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: AppSpacing.small),
            IconButton.filledTonal(
              key: const Key('weather_current_location_button'),
              tooltip: 'Use current location',
              onPressed: widget.onUseCurrentLocation,
              icon: const Icon(Icons.my_location_rounded),
              style: IconButton.styleFrom(
                minimumSize: const Size(56, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ],
        ),
        if (widget.errorMessage case final message?) ...[
          const SizedBox(height: AppSpacing.small),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.medium,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: colors.errorContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: colors.onErrorContainer,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.small),
                Expanded(
                  child: Text(
                    message,
                    style: TextStyle(color: colors.onErrorContainer),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _LocationMenuItem extends StatelessWidget {
  const _LocationMenuItem({
    required this.location,
    required this.onPressed,
    super.key,
  });

  final WeatherLocation location;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return MenuItemButton(
      onPressed: onPressed,
      semanticsLabel: '${location.name}, ${location.subtitle}',
      leadingIcon: CircleAvatar(
        radius: 18,
        backgroundColor: colors.primaryContainer,
        foregroundColor: colors.onPrimaryContainer,
        child: const Icon(Icons.location_on_outlined, size: 20),
      ),
      trailingIcon: const Icon(Icons.north_west_rounded, size: 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            location.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            location.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
