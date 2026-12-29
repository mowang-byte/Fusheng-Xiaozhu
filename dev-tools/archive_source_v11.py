"""Package source + current V1.1 evidence, without editor/build caches."""
from pathlib import Path
import hashlib, sys, zipfile

project=Path(__file__).resolve().parent.parent
dest=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else project.parent/"Fusheng-v1.1-Godot-Project.zip"
temp=dest.with_suffix(".zip.tmp")
with zipfile.ZipFile(temp,"w",zipfile.ZIP_DEFLATED,compresslevel=7) as z:
    for file in sorted(project.rglob("*")):
        if not file.is_file(): continue
        rel=file.relative_to(project)
        if any(p in {".godot",".git","__pycache__",".DS_Store"} for p in rel.parts): continue
        if rel.parts[0]=="evidence":
            if len(rel.parts)<2 or not rel.parts[1].startswith("v11-"): continue
        elif rel.parts[0].startswith("evidence"): continue
        if file.suffix in (".tmp",".bak",".pyc",".zip",".exe"): continue
        z.write(file,Path("Fusheng")/rel)
with zipfile.ZipFile(temp) as z:
    assert z.testzip() is None
    assert "Fusheng/project.godot" in z.namelist()
temp.replace(dest)
print(dest, dest.stat().st_size, hashlib.sha256(dest.read_bytes()).hexdigest())
