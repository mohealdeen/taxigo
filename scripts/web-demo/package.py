"""Bundle the compiled Phase 1 demo for Windows."""
import argparse
import json
from pathlib import Path
from shutil import copy2, copytree
from subprocess import check_output
from zipfile import ZIP_DEFLATED, ZipFile


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--passenger", required=True, type=Path)
    parser.add_argument("--driver", required=True, type=Path)
    parser.add_argument("--stage", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    scripts = Path(__file__).resolve().parent
    repo = scripts.parent.parent
    stage = args.stage.resolve()
    admin = repo / "apps/admin"

    for app, web_build in [("passenger", args.passenger), ("driver", args.driver)]:
        html = (web_build / "index.html").read_text(encoding="utf-8")
        if f'<base href="/{app}/">' not in html:
            raise ValueError(f"{app} must be built with --base-href /{app}/")
        (web_build / "main.dart.js").stat()
        copytree(web_build, stage / "web" / app)

    # The operations dashboard is statically prerendered. Its one demo API
    # endpoint is provided on the same origin by the portable server.
    admin_output = stage / "web/admin"
    copytree(admin / "public", admin_output)
    copytree(admin / ".next/static", admin_output / "_next/static")
    copy2(admin / ".next/server/app/index.html", admin_output / "index.html")
    copy2(admin / "src/app/favicon.ico", admin_output / "favicon.ico")

    fixture = repo / "packages/demo-data/overview.json"
    if json.loads(fixture.read_text(encoding="utf-8"))["mode"] != "simulation":
        raise ValueError("The included API fixture must be simulation data")
    (stage / "data").mkdir()
    copy2(fixture, stage / "data/overview.json")
    copy2(scripts / "README-AR.html", stage)
    licenses = stage / "LICENSES"
    licenses.mkdir()
    for font in ("Inter", "NotoSansArabic"):
        copy2(repo / f"packages/taxigo_ui/assets/fonts/{font}-OFL.txt", licenses)
    go_root = Path(check_output(["go", "env", "GOROOT"], text=True).strip())
    copy2(go_root / "LICENSE", licenses / "Go-LICENSE.txt")
    launcher = (scripts / "START-TAXIGO.bat").read_text(encoding="ascii")
    (stage / "START-TAXIGO.bat").write_text(launcher, encoding="ascii", newline="\r\n")
    for arch in ("x64", "arm64"):
        executable = stage / f"server/TaxiGo-Demo-Server-{arch}.exe"
        with executable.open("rb") as binary:
            if binary.read(2) != b"MZ":
                raise ValueError(f"{executable.name} is not a Windows executable")

    args.output.parent.mkdir(parents=True, exist_ok=True)
    with ZipFile(args.output, "w", ZIP_DEFLATED, compresslevel=6) as archive:
        for path in sorted(stage.rglob("*")):
            if path.is_file():
                archive.write(path, path.relative_to(stage))
    with ZipFile(args.output) as archive:
        if archive.testzip() is not None:
            raise ValueError("The demo archive failed its integrity check")
        print(f"{args.output.name}: {len(archive.namelist())} files")


if __name__ == "__main__":
    main()
