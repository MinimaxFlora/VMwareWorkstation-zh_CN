#!/usr/bin/env python3
"""Build per-version Simplified Chinese replacement packs (zip).

Each pack mirrors the VMware install directory layout: the user backs up
the originals and copies the pack over the installation. No installer and
no apply script are involved. Inputs are verified against versions.json
by size and SHA256, and the network editor files are patched here so the
pack ships ready-to-copy files whose hashes are pinned per build.
"""

import hashlib
import json
import os
import shutil
import subprocess
import sys
import urllib.request
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CACHE = Path(os.environ.get("VMWARE_CACHE", Path.home() / "workspace" / "vmware-cache"))
DIST = ROOT / "dist"
WORK = DIST / "work"


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def verify(path: Path, size: int, expected: str, what: str) -> None:
    if not path.exists() or path.stat().st_size != size or sha256(path) != expected:
        raise SystemExit(f"Verification failed for {what}: {path}")


def fetch(url: str, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    print(f"Downloading {url}")
    urllib.request.urlretrieve(url, path)


def extract(archive: Path, names: list[str], out_dir: Path) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        ["7z", "e", "-y", f"-o{out_dir}", str(archive), *names],
        check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
    )


def patch_vmwarebase(data: bytearray, cfg: dict) -> bytes:
    pattern = bytes.fromhex(cfg["contextPattern"])
    offsets = []
    start = 0
    while True:
        index = bytes(data).find(pattern, start)
        if index < 0:
            break
        offsets.append(index)
        start = index + 1
    if offsets != [cfg["contextOffset"]]:
        raise SystemExit(f"vmwarebase.dll pattern offsets {offsets}, expected [{cfg['contextOffset']}]")
    original = bytes.fromhex(cfg["originalBytes"])
    offset = cfg["offset"]
    if bytes(data[offset:offset + len(original)]) != original:
        raise SystemExit("vmwarebase.dll bytes at patch offset differ")
    data[offset:offset + len(original)] = bytes.fromhex(cfg["patchBytes"])
    return bytes(data)


def patch_vmnetcfg(data: bytearray, cfg: dict) -> bytes:
    title_from = cfg["titleFrom"].encode("utf-16-le")
    title_to = cfg["titleTo"].encode("utf-16-le")
    segment_length = cfg["dialogResourceSize"] - 30
    for offset in cfg["titleOffsets"]:
        if bytes(data[offset:offset + len(title_from)]) != title_from:
            raise SystemExit(f"vmnetcfg.exe title missing at offset {offset}")
        segment = bytes(data[offset:offset + segment_length])
        patched = title_to + segment[len(title_from):]
        data[offset:offset + segment_length] = patched[:segment_length].ljust(segment_length, b"\0")
    return bytes(data)


def instructions(label: str, entry: dict, files: list[tuple[str, str]]) -> str:
    tray = "、vmware-tray.exe" if entry["localization"]["replaceTray"] else ""
    lines = [
        f"VMware Workstation Pro {label} 简体中文汉化包",
        f"适用版本：{entry['productVersion']} build {entry['build']}，其它版本不要覆盖。",
        "",
        "使用方法（顺序不能乱，官方版没装完整之前不要复制汉化文件）：",
        "1. 安装官方版 VMware Workstation。提示重启（或退出码 3010）就必须先重启，",
        "   重启完成前不要复制任何汉化文件，此时官方文件还没全部落地，",
        "   提前覆盖会造成文件版本不一致。",
        "2. 重启后先打开一次 VMware，确认英文版能正常启动，再关闭主窗口。",
        "   英文版打不开就不要汉化，先重新运行对应版本官方安装包做修复安装，",
        "   修好能正常启动再继续。托盘图标右键「退出」灰色点不动是正常现象",
        "   （主窗口开着、有虚拟机在后台运行，或托盘由后台服务托管时会被禁用），",
        "   不要依赖它，下一步用命令统一结束进程和服务。",
        "3. 以管理员身份打开 PowerShell，执行（某个服务提示不存在可忽略）：",
        '   Stop-Service VMAuthdService,VMUSBArbService,"VMware NAT Service",VMnetDHCP -Force -ErrorAction SilentlyContinue',
        "   Stop-Process -Name vmware,vmware-tray,vmware-authd,vmware-usbarbitrator64,vmnetdhcp,vmnat,dllhost -Force -ErrorAction SilentlyContinue",
        "   Start-Sleep -Seconds 5",
        "4. 解压本汉化包（打开到能看到 messages 文件夹的那一层），把除使用说明.txt、",
        "   SHA256SUMS.txt 外的文件和 messages 文件夹复制到 VMware 安装目录覆盖",
        f"   （默认 C:\\Program Files\\VMware\\VMware Workstation；覆盖前先备份同名原文件：vmwarebase.dll、vmnetcfg.exe{tray}）。",
        "   复制完在管理员 PowerShell 启动服务：",
        '   Start-Service VMAuthdService,VMUSBArbService,"VMware NAT Service",VMnetDHCP -ErrorAction SilentlyContinue',
        "5. 按 Win+R 输入 notepad %APPDATA%\\VMware\\preferences.ini 打开（没有就新建），加入一行：",
        '   pref.locale = "zh_CN"',
        "   然后打开 VMware，主界面、托盘、虚拟网络编辑器即为简体中文。",
        "",
        "恢复英文：先按第 3 步结束进程、停止服务，删掉安装目录的",
        "messages\\zh_CN，把备份的原文件复制回去，去掉 preferences.ini 里的",
        "pref.locale 行，再按第 4 步启动服务。",
        "",
        "提示：复制时提示文件被占用，就重启电脑后不要打开 VMware，",
        "先执行第 3 步停止命令，再立刻复制。",
        "报错「无法定位程序输入点 … 于动态链接库 vmwarecui.dll」：vmwarecui.dll",
        "不在汉化包内，是官方文件版本不一致（提示重启没重启、文件未落全，或混了",
        "不同版本文件）。重启后重新运行官方安装包修复安装到同一目录，先确认",
        "英文版能正常启动，再按上面顺序复制汉化。",
        "vmwarebase.dll 与 vmnetcfg.exe 已打汉化补丁，覆盖后官方签名失效，",
        "个别杀毒软件可能误报；版本不对不要覆盖。升级官方版后需重新替换对应汉化包。",
        "",
        "文件清单与 SHA256：",
    ]
    for name, digest in files:
        lines.append(f"  {digest}  {name}")
    lines += [
        "",
        "将被覆盖的原文件哈希（覆盖前核对，对不上说明版本不对）：",
        f"  {entry['patches']['vmwarebase']['originalSha256']}  vmwarebase.dll（原版）",
        f"  {entry['patches']['vmnetcfg']['originalSha256']}  vmnetcfg.exe（原版）",
    ]
    if entry["localization"]["replaceTray"]:
        lines.append(f"  {entry['localization']['officialTray']['sha256']}  vmware-tray.exe（原版）")
    lines += ["", "非官方汉化，与 Broadcom / VMware 无关。资源来源：Lunsit/VMware-Workstation-zh_CN。"]
    return "\r\n".join(lines) + "\r\n"


def build(label: str, entry: dict) -> dict:
    work = WORK / label
    if work.exists():
        shutil.rmtree(work)
    work.mkdir(parents=True)

    official = CACHE / "official" / entry["official"]["fileName"]
    if not official.exists():
        fetch(entry["official"]["url"], official)
    verify(official, entry["official"]["size"], entry["official"]["sha256"], "official installer")

    extract(official, ["Workstation.cab", "Authd.cab"], work)
    extract(work / "Workstation.cab",
            ["_vmware.vmsg_ja", "_vmware.vmsg_es", "vmnetcfg.exe"], work)
    extract(work / "Authd.cab", ["vmwarebase.dll.*"], work)
    base_candidates = [p for p in work.glob("vmwarebase.dll.*")]
    if len(base_candidates) != 1:
        raise SystemExit(f"{label}: expected one Authd vmwarebase.dll, got {base_candidates}")
    base_original = base_candidates[0]
    verify(base_original, entry["patches"]["vmwarebase"]["size"],
           entry["patches"]["vmwarebase"]["originalSha256"], "vmwarebase.dll original")
    verify(work / "vmnetcfg.exe", entry["patches"]["vmnetcfg"]["size"],
           entry["patches"]["vmnetcfg"]["originalSha256"], "vmnetcfg.exe original")
    verify(work / "_vmware.vmsg_ja", entry["localization"]["vmsg"]["targetJa"]["size"],
           entry["localization"]["vmsg"]["targetJa"]["sha256"], "target ja vmsg")
    verify(work / "_vmware.vmsg_es", entry["localization"]["vmsg"]["targetEs"]["size"],
           entry["localization"]["vmsg"]["targetEs"]["sha256"], "target es vmsg")

    loc = entry["localization"]
    source_dir = CACHE / "lunsit" / loc["directory"].split("/")[-1]
    sources = {}
    for item in loc["files"]:
        path = source_dir / item["name"]
        if not path.exists():
            url = (f"https://raw.githubusercontent.com/{loc['repository']}/"
                   f"{loc['commit']}/{loc['directory']}/{item['name']}")
            fetch(url, path)
        verify(path, item["size"], item["sha256"], item["name"])
        sources[item["name"]] = path

    pack_name = f"VMware-Workstation-{label}-zh_CN"
    pack = work / pack_name
    zh_dir = pack / "messages" / "zh_CN"
    zh_dir.mkdir(parents=True)
    shutil.copy2(sources["vmui-zh_CN.dll"], zh_dir / "vmui-zh_CN.dll")
    shutil.copy2(sources["vmappsdk-zh_CN.dll"], zh_dir / "vmappsdk-zh_CN.dll")
    if loc["replaceTray"]:
        shutil.copy2(sources["vmware-tray.exe"], pack / "vmware-tray.exe")

    report = work / "vmsg-report.json"
    subprocess.run([
        sys.executable, str(ROOT / "scripts" / "merge-vmsg.py"),
        "--target-ja", str(work / "_vmware.vmsg_ja"),
        "--target-es", str(work / "_vmware.vmsg_es"),
        "--base", str(sources["vmware.vmsg"]),
        "--manual", str(ROOT / "localization" / "vmsg-manual.json"),
        "--output", str(zh_dir / "vmware.vmsg"),
        "--report", str(report),
    ], check=True)
    generated = loc["vmsg"]["generated"]
    verify(zh_dir / "vmware.vmsg", generated["size"], generated["sha256"], "generated vmsg")
    coverage = json.loads(report.read_text(encoding="utf-8"))

    patched_base = patch_vmwarebase(bytearray(base_original.read_bytes()),
                                    entry["patches"]["vmwarebase"])
    (pack / "vmwarebase.dll").write_bytes(patched_base)
    verify(pack / "vmwarebase.dll", entry["patches"]["vmwarebase"]["size"],
           entry["patches"]["vmwarebase"]["patchedSha256"], "vmwarebase.dll patched")
    patched_cfg = patch_vmnetcfg(bytearray((work / "vmnetcfg.exe").read_bytes()),
                                 entry["patches"]["vmnetcfg"])
    (pack / "vmnetcfg.exe").write_bytes(patched_cfg)
    verify(pack / "vmnetcfg.exe", entry["patches"]["vmnetcfg"]["size"],
           entry["patches"]["vmnetcfg"]["patchedSha256"], "vmnetcfg.exe patched")

    file_hashes = []
    for path in sorted(pack.rglob("*")):
        if path.is_file():
            file_hashes.append((path.relative_to(pack).as_posix(), sha256(path)))
    (pack / "使用说明.txt").write_bytes(
        b"\xef\xbb\xbf" + instructions(label, entry, file_hashes).encode("utf-8"))
    sums = "".join(f"{digest}  {name}\n" for name, digest in file_hashes)
    (pack / "SHA256SUMS.txt").write_text(sums, encoding="ascii")

    zip_path = DIST / f"{pack_name}.zip"
    if zip_path.exists():
        zip_path.unlink()
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for path in sorted(pack.rglob("*")):
            if path.is_file():
                info = zipfile.ZipInfo(path.relative_to(pack).as_posix())
                info.date_time = (2026, 12, 30, 0, 0, 0)
                info.external_attr = 0o644 << 16
                archive.writestr(info, path.read_bytes(), zipfile.ZIP_DEFLATED, 9)
    result = {
        "label": label,
        "zip": str(zip_path),
        "size": zip_path.stat().st_size,
        "sha256": sha256(zip_path),
        "files": [name for name, _ in file_hashes] + ["使用说明.txt", "SHA256SUMS.txt"],
        "vmsgCoverage": coverage,
    }
    print(json.dumps(result, ensure_ascii=True))
    return result


def main() -> None:
    config = json.loads((ROOT / "versions.json").read_text(encoding="utf-8"))
    labels = sys.argv[1:] or list(config["versions"])
    DIST.mkdir(exist_ok=True)
    results = [build(label, config["versions"][label]) for label in labels]
    (DIST / "packages.json").write_text(
        json.dumps(results, ensure_ascii=False, indent=2), encoding="utf-8")


if __name__ == "__main__":
    main()
