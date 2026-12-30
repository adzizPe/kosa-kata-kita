import 'dart:io';
import 'dart:convert';
import 'package:kosa_kata_kita/data/privacy.dart';

void main() {
  const escape = HtmlEscape();
  final sections = privacySections
      .map((entry) {
        final body = escape
            .convert(entry.$2)
            .replaceAll(
              privacyMail,
              '<a href="mailto:$privacyMail">$privacyMail</a>',
            )
            .replaceAll(
              'https://policies.google.com/privacy',
              '<a href="https://policies.google.com/privacy">Kebijakan Privasi Google</a>',
            );
        return '<section><h2>${escape.convert(entry.$1)}</h2><p>$body</p></section>';
      })
      .join('\n');
  File('play-store/kebijakan-privasi.html').writeAsStringSync(
    '''<!doctype html>
<html lang="id"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Kebijakan Privasi Kosa Kata Kita (K3) | Azurium Digital Studio</title>
<style>
:root{color-scheme:light dark}*{box-sizing:border-box}body{margin:0;background:#f1f6ff;color:#142848;font:1.05rem/1.7 system-ui,sans-serif}header{background:radial-gradient(ellipse at 90% 0,#4356c9,transparent 68%),#081849;color:white}main,header div{max-width:46rem;padding:2rem 1.4rem 3rem;margin:auto}strong{color:#ffe18b}h1{font-size:clamp(2rem,6vw,3rem);line-height:1.12;margin:1.5rem 0 .5rem}h2{font-size:1.26rem;margin:0 0 .4rem}p{margin:0}section{padding:1.3rem 0;border-bottom:1px solid #7890bb55}a{color:#1849ac;overflow-wrap:anywhere}@media(prefers-color-scheme:dark){body{background:#081329;color:#e6eeff}a{color:#85dfff}}
</style></head><body><header><div><strong>Kosa Kata Kita (K3)</strong><h1>Kebijakan Privasi</h1><p>Azurium Digital Studio · $privacyDate</p></div></header><main>$sections</main></body></html>''',
  );
}
