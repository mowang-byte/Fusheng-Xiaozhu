#!/usr/bin/env python3
"""Rebuild a static site using the verified Godot 4.8 single-thread Web shell
from the previously released V1.4 web archive and a fresh Godot Web PCK.
No network, no third-party service dependencies."""
import argparse, gzip, hashlib, json, re, zipfile
from pathlib import Path
p=argparse.ArgumentParser()
p.add_argument("old_web_archive",type=Path)
p.add_argument("fresh_pck",type=Path)
p.add_argument("site_dir",type=Path)
a=p.parse_args()
root=a.site_dir
if root.exists() and any(root.iterdir()):raise SystemExit("use an empty destination directory")
root.mkdir(parents=True,exist_ok=True)
with zipfile.ZipFile(a.old_web_archive) as z:
    loader=z.read("chunk-loader.js").decode()
    manifest=json.loads(re.search(r'const manifest = (\{.*?\});',loader,re.S).group(1))
    wasm=b"".join(gzip.decompress(z.read(part["path"])) for part in manifest["index.wasm"]["parts"])
    assert len(wasm)==manifest["index.wasm"]["size"] and hashlib.sha256(wasm).hexdigest()==manifest["index.wasm"]["sha256"]
    assert wasm[:4]==b'\x00asm'
    for item in z.infolist():
        if item.is_dir() or item.filename.startswith("chunks/index.pck.") or item.filename in ["index.html","chunk-loader.js"]:continue
        target=root/item.filename
        assert root.resolve() in target.resolve().parents
        target.parent.mkdir(parents=True,exist_ok=True)
        target.write_bytes(z.read(item.filename))
    html=z.read("index.html").decode()
data=a.fresh_pck.read_bytes()
assert data[:4]==b"GDPC"
parts=[]
for i,offset in enumerate(range(0,len(data),8*1024*1024)):
    chunk=data[offset:offset+8*1024*1024]
    name=f"chunks/v15-index.pck.{i:02d}.bin"
    dest=root/name;dest.parent.mkdir(parents=True,exist_ok=True)
    gz=gzip.compress(chunk,compresslevel=6,mtime=0)
    dest.write_bytes(gz)
    parts.append({"path":name,"size":len(chunk),"gzip_size":len(gz)})
manifest["index.pck"]={"size":len(data),"sha256":hashlib.sha256(data).hexdigest(),"type":"application/octet-stream","parts":parts}
loader=re.sub(r'const manifest = \{.*?\};',lambda _: "const manifest = "+json.dumps(manifest,separators=(",",":"))+";",loader,count=1,flags=re.S)
(root/"chunk-loader.js").write_text(loader)
html=re.sub(r'"index.pck":\d+',f'"index.pck":{len(data)}',html)
html=html.replace('"ensureCrossOriginIsolationHeaders":true','"ensureCrossOriginIsolationHeaders":false')
html=html.replace("<title>浮生小筑</title>","<title>浮生小筑 · 山野归乡 V1.5</title>")
html=html.replace("正在加载《浮生小筑》 · 首次加载请稍候…","正在加载《浮生小筑》V1.5 · 山野归乡 · 首次加载请稍候…")
(root/"index.html").write_text(html)
for name,item in manifest.items():
    b=b"".join(gzip.decompress((root/x["path"]).read_bytes()) for x in item["parts"])
    assert len(b)==item["size"] and hashlib.sha256(b).hexdigest()==item["sha256"]
assert max(f.stat().st_size for f in root.rglob("*") if f.is_file())<10*1024*1024
print("Verified engine wasm and new game pack:",manifest["index.pck"]["sha256"],len(data))
