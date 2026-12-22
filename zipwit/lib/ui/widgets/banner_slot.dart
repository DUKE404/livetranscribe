import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../app_state.dart';
import 'kit.dart';

/// A banner inside scrolling lists only: never beside game controls or the
/// navigation bar, and with clear space around it.
class BannerSlot extends ConsumerStatefulWidget {
  const BannerSlot({super.key});
  @override
  ConsumerState<BannerSlot> createState() => _BannerSlotState();
}

class _BannerSlotState extends ConsumerState<BannerSlot> {
  BannerAd? _ad;
  AdSize? _size;
  bool _requested = false;
  late final _ads = ref.read(servicesProvider).ads;

  @override
  void initState() {
    super.initState();
    _ads.addListener(_sync);
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  void _sync() {
    if (!mounted) return;
    if (!_ads.bannersAllowed) {
      if (_ad != null) {
        unawaited(_ad!.dispose());
        setState(() => _ad = null);
      }
      return;
    }
    if (_requested) return;
    _requested = true;
    final box = context.findRenderObject() as RenderBox?;
    final width = (box?.size.width ?? 320).clamp(280, 560).toInt();
    late final BannerAd ad;
    ad = _ads.createBanner(
      width,
      onLoaded: () async {
        final size = await ad.getPlatformAdSize();
        if (!mounted || size == null) return unawaited(ad.dispose());
        setState(() {
          _ad = ad;
          _size = size;
        });
      },
      onFailed: () {},
    );
    unawaited(ad.load());
  }

  @override
  void dispose() {
    _ads.removeListener(_sync);
    unawaited(_ad?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _ad == null
      ? const SizedBox(width: double.infinity)
      : Padding(
          padding: const EdgeInsets.symmetric(vertical: 28),
          child: Column(
            children: [
              Text(context.l.advertisement, style: TextStyle(fontSize: 11, color: context.sw.muted)),
              const SizedBox(height: 6),
              SizedBox(
                width: _size!.width.toDouble(),
                height: _size!.height.toDouble(),
                child: AdWidget(ad: _ad!),
              ),
            ],
          ),
        );
}
