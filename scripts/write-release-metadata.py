import json
import sys
from pathlib import Path

version, repo, directory, apk_bytes = sys.argv[1:]
Path(directory, "release.json").write_text(json.dumps({
    "version": version,
    "webUrl": "./app/",
    "apkUrl": f"https://github.com/{repo}/releases/download/v{version}/darsato.apk",
    "apkBytes": int(apk_bytes),
    "releasesUrl": f"https://github.com/{repo}/releases",
}, indent=2) + "\n", encoding="utf-8")
