"""Download the UCI thyroid train and test files."""

import argparse
from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.request import urlopen


BASE_URL = "https://archive.ics.uci.edu/ml/machine-learning-databases/thyroid-disease/"
DATA_FILES = ("allhypo.data", "allhypo.test")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--data-dir", type=Path, default=Path("data"))
    data_dir = parser.parse_args().data_dir
    data_dir.mkdir(parents=True, exist_ok=True)

    for filename in DATA_FILES:
        destination = data_dir / filename
        if destination.is_file() and destination.stat().st_size > 0:
            print(f"Already present: {destination}")
            continue

        print(f"Downloading {filename} to {destination}", flush=True)
        with urlopen(BASE_URL + filename, timeout=30) as response:
            contents = response.read()
        if not contents.strip():
            raise ValueError(f"UCI returned an empty file for {filename}")

        with TemporaryDirectory(dir=data_dir) as temp_dir:
            temporary_file = Path(temp_dir) / filename
            temporary_file.write_bytes(contents)
            temporary_file.replace(destination)


if __name__ == "__main__":
    main()
