#!/usr/bin/env python3
import hashlib, json, pathlib, re, subprocess, sys
root=pathlib.Path.home()/"qp-cosmic/math/lean"
logs=root.parent.parent/"logs"
def git(p,*args):
    return subprocess.check_output(["git","-C",str(p),*args])
m=json.loads((root/"lake-manifest.json").read_text())
original=(logs/"upstream-lake-manifest.json").read_bytes()
assert (root/"lake-manifest.json").read_bytes()==original
rows=[]
for p in m["packages"]:
    name=p["name"].strip("«»")
    path=root/".lake/packages"/name
    head=git(path,"rev-parse","HEAD").decode().strip()
    if head!=p["rev"]: raise RuntimeError(f"{name}: revision drift {head}")
    diff=git(path,"diff","--binary","HEAD")
    patch=root/"patches"/f"{name}-lean4341.patch"
    patch_expected=patch.exists()
    if patch_expected:
        subprocess.run(["git","-C",str(path),"apply","--reverse","--check",str(patch)],check=True)
    elif diff:
        raise RuntimeError(f"{name}: unexpected changes to tracked dependency files")
    rows.append({"name":name,"url":p["url"],"revision":head,"upstream_compatibility_patch":str(patch.relative_to(root)) if patch_expected else None,
                 "patch_sha256":hashlib.sha256(patch.read_bytes()).hexdigest() if patch_expected else None,
                 "tracked_diff_sha256":hashlib.sha256(diff).hexdigest(),"tracked_files_changed":git(path,"diff","--name-only","HEAD").decode().splitlines()})
(logs/"dependency-audit.json").write_text(json.dumps(rows,indent=2)+"\n")
print(f"{len(rows)}/{len(rows)} package commits match; {sum(r['upstream_compatibility_patch'] is not None for r in rows)} upstream compatibility patch files reverse-check")
targets=["ComparatorChallenges.CosmicCensorship","OAI.MathematicalPhysics.VacuumCollapse.CosmicCensorship.CosmicCensorship"]
for t in targets:
    seen=set(); external=set(); stack=[t]; lines=0
    while stack:
        mod=stack.pop()
        if mod in seen: continue
        f=root/(mod.replace(".","/")+".lean")
        if not f.is_file(): external.add(mod);continue
        seen.add(mod)
        s=f.read_text(encoding="utf-8");lines+=len(s.splitlines())
        for match in re.finditer(r"(?m)^\s*(?:(?:public|private|meta)\s+)*import\s+([^\n]+)",s):
            group=match.group(1).split("--",1)[0].split()
            for item in group:
                if re.fullmatch(r"[\w.]+", item): stack.append(item)
    print(f"{t}: {len(seen)} reachable local modules, ~{lines} source lines, {len(external)} distinct external import labels (lexical approximation, not a build trace)")
    (logs/(t.split(".")[-1]+"-"+str(len(seen))+"-static-imports.txt")).write_text("\n".join(sorted(seen))+"\n")
assert not (root/".lake/build").exists(), "root project build directory exists; investigate before proof"
print("No root-project .lake/build directory; target has not been compiled in setup.")
