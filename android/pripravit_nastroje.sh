#!/bin/sh
# Stáhne nástroje pro stavbu APK z npm (Google Maven není potřeba). Spustit jednou.
set -e
cd "$(dirname "$0")"
mkdir -p tools && cd tools
for p in @drxiaozhi/minapk@0.4.0 aaptjs3@2.0.2 @fontsource/baloo-2@5.3.0 @fontsource/nunito@5.3.0 @fontsource/vt323@5.3.0; do npm pack "$p" >/dev/null 2>&1; done
# Balíčky jsou od třetích stran a apksigner dostává podpisový klíč: rozbalí se jen přesně ty, které byly ověřené
# 22. 12. 2026 (otisky SHA-256). Při změně verze otisky aktualizovat až po kontrole nového balíčku.
sha256sum -c --quiet - <<'OTISKY' || { echo "CHYBA: stažené nástroje se liší od ověřených. Nestavím." >&2; rm -f *.tgz; exit 1; }
26031bd1acb577edce91675ae92daf63cf85795d4e2399333edeb994dd9197e9  aaptjs3-2.0.2.tgz
d22fccaba9a909cf02f196c91ca1e45ac9cb4b32c6e16cf0493182d26c071417  drxiaozhi-minapk-0.4.0.tgz
9329959b797c3dde7325b0957bce0584e9962322e297c0ca4f0cc97ac3640c84  fontsource-baloo-2-5.3.0.tgz
4d8e1fb4f4a40c125c7a302b21e5c6810b86569b60bac0fa0405c04380f4c77b  fontsource-nunito-5.3.0.tgz
aca9d83456bcebf445920008ac46e275206d48efd8360eb9cc4c6a04d45bcaf0  fontsource-vt323-5.3.0.tgz
OTISKY
for f in *.tgz; do d=${f%.tgz}; mkdir -p "$d" && tar xzf "$f" -C "$d"; done
chmod +x aaptjs3-2.0.2/package/bin/x64/linux/aapt2
echo "Nástroje připravené v tools/"
