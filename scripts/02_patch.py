#!/usr/bin/env python3
import os
import re
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
ENV = ROOT / "config.env"

def load_env(path: Path):
    data = {}
    for line in path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        k, v = line.split("=", 1)
        data[k.strip()] = v.strip().strip('"').strip("'")
    return data

cfg = load_env(ENV)
work_dir = ROOT / cfg["WORK_DIR"]
new_label = cfg.get("NEW_LABEL", "StudyTodo-Modified")
manifest_path = work_dir / "AndroidManifest.xml"
strings_path = work_dir / "res" / "values" / "strings.xml"

if not work_dir.exists():
    raise SystemExit(f"[ERROR] Decoded directory not found: {work_dir}")
if not manifest_path.exists():
    raise SystemExit(f"[ERROR] AndroidManifest.xml not found: {manifest_path}")

ANDROID_NS = "http://schemas.android.com/apk/res/android"
ET.register_namespace("android", ANDROID_NS)

def android_attr(name: str) -> str:
    return f"{{{ANDROID_NS}}}{name}"

# 1) Modify app label resource/string so the change is visible after installation.
if strings_path.exists():
    tree = ET.parse(strings_path)
    root = tree.getroot()
    app_name_node = None
    for item in root.findall("string"):
        if item.attrib.get("name") == "app_name":
            app_name_node = item
            break
    if app_name_node is None:
        app_name_node = ET.SubElement(root, "string", {"name": "app_name"})
    old = app_name_node.text or ""
    app_name_node.text = new_label
    tree.write(strings_path, encoding="utf-8", xml_declaration=True)
    print(f"[OK] res/values/strings.xml app_name: {old!r} -> {new_label!r}")
else:
    tree = ET.parse(manifest_path)
    root = tree.getroot()
    app = root.find("application")
    if app is None:
        raise SystemExit("[ERROR] <application> not found in manifest")
    old = app.attrib.get(android_attr("label"), "")
    app.set(android_attr("label"), new_label)
    tree.write(manifest_path, encoding="utf-8", xml_declaration=True)
    print(f"[OK] AndroidManifest.xml application label: {old!r} -> {new_label!r}")

# 2) Add a small marker meta-data into manifest for verification.
tree = ET.parse(manifest_path)
root = tree.getroot()
app = root.find("application")
if app is None:
    raise SystemExit("[ERROR] <application> not found in manifest")
marker_name = "apktool.repack.demo"
found = False
for md in app.findall("meta-data"):
    if md.attrib.get(android_attr("name")) == marker_name:
        md.set(android_attr("value"), "modified_by_script")
        found = True
        break
if not found:
    md = ET.SubElement(app, "meta-data")
    md.set(android_attr("name"), marker_name)
    md.set(android_attr("value"), "modified_by_script")
tree.write(manifest_path, encoding="utf-8", xml_declaration=True)
print("[OK] Added manifest meta-data marker")

# 3) Try to insert a log line into launcher activity smali.
def parse_package_and_launcher(manifest: Path):
    text = manifest.read_text(encoding="utf-8")
    pkg_match = re.search(r'package="([^"]+)"', text)
    pkg = pkg_match.group(1) if pkg_match else ""
    tree = ET.parse(manifest)
    root = tree.getroot()
    for activity_tag in ["activity", "activity-alias"]:
        for act in root.findall(f".//{activity_tag}"):
            for intent in act.findall("intent-filter"):
                has_main = any(a.attrib.get(android_attr("name")) == "android.intent.action.MAIN" for a in intent.findall("action"))
                has_launcher = any(c.attrib.get(android_attr("name")) == "android.intent.category.LAUNCHER" for c in intent.findall("category"))
                if has_main and has_launcher:
                    name = act.attrib.get(android_attr("targetActivity")) or act.attrib.get(android_attr("name"))
                    if name:
                        if name.startswith("."):
                            name = pkg + name
                        return pkg, name
    return pkg, ""

def smali_path_for_class(class_name: str):
    rel = class_name.replace(".", "/") + ".smali"
    for base in [work_dir / "smali", *sorted(work_dir.glob("smali_classes*"))]:
        p = base / rel
        if p.exists():
            return p
    return None

specified = cfg.get("MAIN_ACTIVITY_SMALI", "")
if specified:
    smali_path = work_dir / specified
else:
    _, launcher = parse_package_and_launcher(manifest_path)
    smali_path = smali_path_for_class(launcher) if launcher else None

if smali_path and smali_path.exists():
    txt = smali_path.read_text(encoding="utf-8", errors="ignore")
    if "APKTOOL_REPACK_DEMO" in txt:
        print(f"[OK] Smali log marker already exists in {smali_path.relative_to(work_dir)}")
    else:
        # Insert after .locals in onCreate if possible. Increase .locals to at least 2.
        pattern = re.compile(r'(\.method[^\n]* onCreate\(Landroid/os/Bundle;\)V\n)(.*?)(\.end method)', re.S)
        m = pattern.search(txt)
        if m:
            body = m.group(2)
            body = re.sub(r'\.locals\s+(\d+)', lambda mm: f".locals {max(int(mm.group(1)), 2)}", body, count=1)
            insert_after = re.search(r'\.locals\s+\d+\n', body)
            log_code = (
                '    const-string v0, "APKTOOL_REPACK_DEMO"\n'
                '    const-string v1, "HelloWorldSelfAware APK modified and repacked successfully"\n'
                '    invoke-static {v0, v1}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I\n\n'
            )
            if insert_after:
                idx = insert_after.end()
                body = body[:idx] + log_code + body[idx:]
                txt = txt[:m.start(2)] + body + txt[m.end(2):]
                smali_path.write_text(txt, encoding="utf-8")
                print(f"[OK] Inserted Log.d marker into {smali_path.relative_to(work_dir)}")
            else:
                print(f"[WARN] Could not locate .locals in onCreate: {smali_path.relative_to(work_dir)}")
        else:
            print(f"[WARN] Could not locate onCreate(Bundle) in {smali_path.relative_to(work_dir)}")
else:
    print("[WARN] Launcher activity smali not found automatically. Resource/manifest patch still completed.")
