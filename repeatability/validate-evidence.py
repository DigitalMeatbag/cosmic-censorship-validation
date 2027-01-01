"""Offline checks of the reviewed publication candidate; no proof or network execution."""
from pathlib import Path
import json, hashlib, re, datetime

ROOT=Path(__file__).resolve().parent.parent
def read(p): return p.read_text(encoding='utf-8-sig')
def load(p): return json.loads(read(p))
def digest(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def jsonl(p): return [json.loads(x) for x in read(p).splitlines() if x.strip()]

def verify():
    entries=dict((n,h) for h,n in (line.split('  ',1) for line in read(ROOT/'SHA256SUMS').splitlines()))
    assert len(entries)==len(read(ROOT/'SHA256SUMS').splitlines())
    for n,h in entries.items(): assert digest(ROOT/n)==h,n
    for row in load(ROOT/'repeatability/provenance.json'):
        assert digest(ROOT/'repeatability'/row['destination'])==row['published_sha256']
        assert (row['original_sha256']==row['published_sha256'])==(row['transformation']=='exact retained bytes')
    results=load(ROOT/'reports/repeatability-results.json')
    for name, target, outer, container in (
        ('original',ROOT/'logs/verify-20270101T040741Z',ROOT/'logs/launcher',ROOT/'environment/container-final-state.json'),
        ('replay',ROOT/'repeatability/target',ROOT/'repeatability/environment',ROOT/'repeatability/environment/container-final-state.json')):
        expect=results[name]
        stdout=read(target/'stdout.txt')
        assert all(stdout.count(marker)==1 for marker in ('nanoda kernel accepts the solution','Lean default kernel accepts the solution','Your solution is okay!'))
        assert list(map(int,re.findall(r'Build completed successfully \((\d+) jobs\)',stdout)))==expect['jobs']
        timing=read(target/'time.txt')
        def val(k):return re.search(re.escape(k)+r':\s*(.+)',timing).group(1).strip()
        for k,v in [('User time (seconds)','user_cpu_seconds'),('System time (seconds)','system_cpu_seconds'),('Maximum resident set size (kbytes)','gnu_time_max_rss_kib')]:
            assert float(val(k))==expect[v],(name,k)
        assert sum(float(x)*60**i for i,x in enumerate(reversed(val('Elapsed (wall clock) time (h:mm:ss or m:ss)').split(':'))))==expect['gnu_elapsed_seconds']
        assert round((float(val('User time (seconds)'))+float(val('System time (seconds)')))/3600,3)==expect['cpu_hours']
        assert int(val('Exit status'))==int(read(target/'exit-status.txt'))==int(read(target/'wrapper-exit-status.txt'))==0
        start=read(target/'start-utc.txt').strip(); end=read(target/'end-utc.txt').strip()
        assert start==expect['start_utc'] and end==expect['end_utc']
        assert (datetime.datetime.fromisoformat(end.replace('Z','+00:00'))-datetime.datetime.fromisoformat(start.replace('Z','+00:00'))).total_seconds()==expect['elapsed_timestamp_seconds']
        assert load(container)['ExitCode']==0 and not load(container)['OOMKilled']
        res=jsonl(outer/'resource-samples.jsonl'); high=jsonl(outer/'launcher-highwater-samples.jsonl')
        def peak(k):return max(int(m.group(1)) for x in high if (m:=re.search(re.escape(k)+r'\s+(\d+)',x['metrics'])))
        assert len(res)==expect['resource_samples'] and len(high)==expect['highwater_samples']
        for key,field in [('/memory.max_usage_in_bytes','cgroup_peak_bytes'),('VmHWM:','qemu_vmhwm_kib'),('/memory.failcnt','max_failcnt')]:
            assert peak(key)==expect[field]
        for key,field in [('host_available_kib','host_min_available_kib'),('host_commit_free_kib','host_min_commit_free_kib'),('host_disk_free_bytes','host_min_disk_free_bytes')]:
            assert min(x[key] for x in res)==expect[field]
        assert max(x['wsl_rss_bytes'] for x in res)==expect['host_max_wsl_rss_bytes']
    for n in ('dependency-audit.json','upstream-lake-manifest.json','pinned-sha256.txt'):
        assert digest(ROOT/'repeatability/environment'/n)==digest(ROOT/'environment'/n)
    audit=load(ROOT/'repeatability/environment/dependency-audit.json')
    manifest=load(ROOT/'repeatability/environment/upstream-lake-manifest.json')
    assert {x['name']:x['revision'] for x in audit}=={x['name'].strip('\u00ab\u00bb'):x['rev'] for x in manifest['packages']}
    assert len(audit)==59 and sum(x['upstream_compatibility_patch'] is not None for x in audit)==27
    def binaries(p):
        return {l.split()[1].split('/')[-1]:l.split()[0] for l in read(p).splitlines() if re.match(r'^[a-f0-9]{64}  /home/verifier/.local/bin/(comparator|lean4export|landrun|nanoda_bin)$',l)}
    assert binaries(ROOT/'repeatability/environment/versions.txt')==binaries(ROOT/'environment/versions.txt')==binaries(ROOT/'repeatability/controls/resize-binary-hashes.txt')
    for d,prefix in [(ROOT/'logs/preparation','resize-'),(ROOT/'repeatability/controls','resize-')]:
        for log in ('positive.log','second-positive.log'):
            x=read(d/(prefix+log))
            assert 'nanoda kernel accepts the solution' in x and 'Lean default kernel accepts the solution' in x and 'Exit status: 0' in x
        x=read(d/(prefix+'negative.log'))
        assert 'unauthorizedSmokeAxiom' in x and 'Exit status: 1' in x
    for p in [ROOT/'README.md',ROOT/'reports/repeatability-report.md',ROOT/'repeatability/README.md']:
        for link in re.findall(r'\]\(([^)]+)\)',read(p)):
            if not re.match(r'^(?:https?://|mailto:|#)',link):assert (p.parent/link.split('#')[0]).exists(),(p,link)
    for n in entries:
        p=ROOT/n
        if p.suffix=='.json':load(p)
        elif p.suffix=='.jsonl':jsonl(p)
    print(f'PASS: {len(entries)} checksums, provenance destination hashes, both outcomes, timing/resource summaries, dependency/recorded tool hashes, controls, relative links and structured data parsed. No guest or network execution.')
if __name__=='__main__':verify()
