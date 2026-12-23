"""Package the AJNETWORKS PC Audit kit into a distributable ZIP archive."""

import argparse
from pathlib import Path
import zipfile

KIT_FILES = (
    "AJNETWORKS-PC-Audit.ps1",
    "Run-PC-Audit.cmd",
    "README.txt",
)


def build_kit(source_dir: Path, output_zip: Path) -> Path:
    """Create AJNETWORKS-PC-Audit-Kit.zip from the standalone kit files."""
    missing = [name for name in KIT_FILES if not (source_dir / name).is_file()]
    if missing:
        raise FileNotFoundError(
            f"Missing kit file(s) in {source_dir}: {', '.join(missing)}"
        )

    output_zip.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(output_zip, "w", zipfile.ZIP_DEFLATED) as zf:
        for name in KIT_FILES:
            zf.write(source_dir / name, arcname=name)
    return output_zip


def main() -> None:
    repo_root = Path(__file__).resolve().parent
    default_source = repo_root / "tools" / "pc-audit"
    default_output = default_source / "AJNETWORKS-PC-Audit-Kit.zip"

    parser = argparse.ArgumentParser(
        description="Bundle the AJNETWORKS PC Audit PowerShell kit into a ZIP."
    )
    parser.add_argument(
        "--source-dir",
        type=Path,
        default=default_source,
        help=f"Directory containing kit files (default: {default_source})",
    )
    parser.add_argument(
        "--output",
        type=Path,
        default=default_output,
        help=f"Output ZIP path (default: {default_output})",
    )
    args = parser.parse_args()

    zip_path = build_kit(args.source_dir, args.output)
    print(f"Created: {zip_path}")


if __name__ == "__main__":
    main()
