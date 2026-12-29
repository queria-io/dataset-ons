"""Fetch the two Census 2021 postcode tables published by Nomis."""
import hashlib
import shutil
import time
import urllib.error
import urllib.request
from pathlib import Path

BASE = "https://www.nomisweb.co.uk/output/census/2021/pcd_"
DIGESTS = {
    "p001": "f554845534c21ac82c98b1f2dc7865864c7ab28fd88bff9efc5034fb23e55445",
    "p002": "9e91a0e17deb6d3d0356c0f8db86fe5eb5b61f8f2e845470a0805a1e83fdcded",
}


def digest(path):
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


def fetch_all(out: Path) -> None:
    out.mkdir(parents=True, exist_ok=True)
    paused = out / "postcode-download-paused"
    for table, expected in DIGESTS.items():
        dest = out / (table + ".csv")
        if dest.exists() and digest(dest) == expected:
            continue
        if paused.exists():
            raise RuntimeError("Check Nomis access before resuming")
        temp = dest.with_suffix(".part")
        time.sleep(1.1)
        try:
            with urllib.request.urlopen(BASE + dest.name, timeout=180) as src, temp.open("wb") as dst:
                shutil.copyfileobj(src, dst)
        except urllib.error.HTTPError as error:
            if error.code in (403, 429):
                paused.touch()
            raise
        if digest(temp) != expected:
            raise ValueError(f"Check changed Nomis release for {table}")
        temp.replace(dest)


if __name__ == "__main__":
    fetch_all(Path("data/census"))
