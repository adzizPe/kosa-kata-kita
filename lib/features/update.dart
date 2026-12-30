part of '../app.dart';

/// Only the signed-in Play account knows which testing track is eligible.
class PlayUpdates {
  static const _channel = MethodChannel('k3/updates');
  Future<bool?> available() async {
    try {
      return await _channel
          .invokeMethod<bool>('available')
          .timeout(const Duration(seconds: 8));
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    } on TimeoutException {
      return null;
    }
  }

  Future<bool> open() async {
    for (final uri in const [
      'market://details?id=com.games.k3',
      'https://play.google.com/store/apps/details?id=com.games.k3',
    ]) {
      try {
        if (await launchUrl(
          Uri.parse(uri),
          mode: LaunchMode.externalApplication,
        ).timeout(const Duration(seconds: 5))) {
          return true;
        }
      } on PlatformException {
        continue;
      } on MissingPluginException {
        continue;
      } on TimeoutException {
        continue;
      }
    }
    return false;
  }
}

class _UpdatePanel extends StatelessWidget {
  final VoidCallback? open;
  final bool failed;
  const _UpdatePanel(this.open, this.failed);

  @override
  Widget build(BuildContext context) {
    const title = 'Pembaruan wajib';
    const action = 'Perbarui sekarang';
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/expedition/samudra.png',
              cacheWidth: 720,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
            const ColoredBox(color: Color(0x77020731)),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 28,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 358),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: const Color(0xff70dcff),
                          width: 2,
                        ),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xff124398),
                            Color(0xff061b55),
                            Color(0xff04133a),
                          ],
                          stops: [0, .42, 1],
                        ),
                        boxShadow: const [
                          BoxShadow(color: Color(0x69109aff), blurRadius: 23),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _prizeIcon(Prize.rockets, 78),
                          const SizedBox(height: 14),
                          Semantics(
                            header: true,
                            child: expeditionText(title, size: 26, color: gold),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            failed
                                ? 'Google Play belum bisa dibuka. Periksa koneksi atau cari Kosa Kata Kita (K3) di Play Store.'
                                : 'Versi baru K3 sudah tersedia. Perbarui game di Google Play untuk melanjutkan permainan.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              height: 1.4,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            height: 54,
                            width: double.infinity,
                            child: Press(
                              action,
                              open,
                              keyFace(
                                open == null ? 'Membuka Google Play' : action,
                                tone: KeyTone.green,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
