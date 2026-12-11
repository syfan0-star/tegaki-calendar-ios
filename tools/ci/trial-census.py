#!/usr/bin/env python3
# r151-alt-ink1 only (1.5.1 trial 3, L63), never merged. The census of one simulator's processes, every 5 s, as JSON lines.
"""trial-census.py <udid> <id> <T0 epoch> <out.jsonl> [max seconds]

The first line ("kind": "head", "v": 2) has hw.ncpu, hw.memsize and the page size. Then every 5 s one line ("kind": "s"):
- the simulator's whole process tree: every descendant of the launchd_sim whose command line holds <udid> (not a top 12);
- per family the count, the RSS (MB) and the CPU (%) of its processes in that tree, by these patterns on `ps` command lines:
    chronod          /chronod(\\s|$)
    posterboard      /PosterBoard(\\.app)?/PosterBoard|/PosterBoard(\\s|$)
    poster_appex     (?i:poster)[^/]*\\.appex/
    widget_appex     \\.appex/.*(?i:widget)|(?i:widget)[^/]*\\.appex/|/(NewsToday[^/]*|NewsTag|[^/]*ControlsExtension)\\.appex/
                     (the News widgets and the Control Center controls have no "widget" in their names)
    widget_renderer  WidgetRenderer
    any_appex        \\.appex/
    springboard      /SpringBoard(\\s|$)
  the names of the extensions alive (poster, widget, all), and the pids of SpringBoard, PosterBoard and chronod (a new
  SpringBoard pid = SpringBoard was restarted);
- the host: its process count and CPU, the 5 processes with the most CPU, and the crash reporting family
  (ReportCrash, ReportMemoryException, spindump, coresymbolicationd, osanalyticshelper, SubmitDiagInfo) host-wide, by the
  name of the program (the first word of the command line, without its folder: "ReportCrash agent" is ReportCrash);
- vm_stat (free, compressor, pageins, pageouts, swapins, swapouts, in pages), vm.swapusage and vm.loadavg;
- "o": seconds since T0, "dt": the seconds the sample took (a long dt or a long gap between lines: the host stalled).
It never stops the step: every error is caught (and written to stderr), and it ends by itself when its parent shell is gone
(also when the parent was already gone at its start: parent pid 1) or after [max seconds] (9000 by default)."""
import json, os, re, subprocess, sys, time

PAT = [
    ('chronod', re.compile(r'/chronod(\s|$)')),
    ('posterboard', re.compile(r'/PosterBoard(\.app)?/PosterBoard|/PosterBoard(\s|$)')),
    ('poster_appex', re.compile(r'(?i:poster)[^/]*\.appex/')),
    ('widget_appex', re.compile(r'\.appex/.*(?i:widget)|(?i:widget)[^/]*\.appex/|/(NewsToday[^/]*|NewsTag|[^/]*ControlsExtension)\.appex/')),
    ('widget_renderer', re.compile(r'WidgetRenderer')),
    ('any_appex', re.compile(r'\.appex/')),
    ('springboard', re.compile(r'/SpringBoard(\s|$)')),
]
CRASH = re.compile(r'^(ReportCrash|ReportMemoryException|spindump|coresymbolicationd|osanalyticshelper|SubmitDiagInfo)$')
APPEX = re.compile(r'([^/]+)\.appex/')


def run(args):
    try:
        return subprocess.run(args, capture_output=True, text=True, timeout=20).stdout
    except Exception as e:  # noqa: BLE001 (the census never stops the step)
        sys.stderr.write('%s: %r\n' % (' '.join(args), e))
        return ''


def base(cmd):
    first = cmd.split(' -', 1)[0].strip()
    return first.rsplit('/', 1)[-1][:40]


def prog(cmd):
    words = cmd.split()
    return words[0].rsplit('/', 1)[-1] if words else ''


def ps():
    rows = []
    for line in run(['ps', '-A', '-o', 'pid=,ppid=,rss=,pcpu=,command=']).splitlines():
        p = line.split(None, 4)
        if len(p) < 5:
            continue
        try:
            rows.append((int(p[0]), int(p[1]), int(p[2]), float(p[3]), p[4]))
        except ValueError:
            pass
    return rows


def vm():
    d = {}
    page = None
    for line in run(['vm_stat']).splitlines():
        m = re.search(r'page size of (\d+) bytes', line)
        if m:
            page = int(m.group(1))
        elif ':' in line:
            k, v = line.split(':', 1)
            try:
                d[k.strip()] = int(v.strip().rstrip('.'))
            except ValueError:
                pass
    return page, {'free': d.get('Pages free'), 'compressor': d.get('Pages occupied by compressor'),
                  'pageins': d.get('Pageins'), 'pageouts': d.get('Pageouts'),
                  'swapins': d.get('Swapins'), 'swapouts': d.get('Swapouts'),
                  'swap': run(['sysctl', '-n', 'vm.swapusage']).strip(), 'load': run(['sysctl', '-n', 'vm.loadavg']).strip()}


def sample(udid, t0):
    t = time.time()
    rows = ps()
    kids = {}
    for pid, ppid, rss, cpu, cmd in rows:
        kids.setdefault(ppid, []).append(pid)
    byp = {r[0]: r for r in rows}
    roots = [r[0] for r in rows if 'launchd_sim' in r[4] and udid in r[4]]
    tree, stack = set(), list(roots)
    while stack:
        p = stack.pop()
        if p in tree:
            continue
        tree.add(p)
        stack.extend(kids.get(p, []))
    fam = {k: [0, 0, 0.0] for k, _ in PAT}
    names = {'poster_appex': {}, 'widget_appex': {}, 'any_appex': {}}
    pids = {'springboard': [], 'posterboard': [], 'chronod': []}
    tot = [0, 0, 0.0]
    hot = []
    for p in tree:
        _, _, rss, cpu, cmd = byp[p]
        tot[0] += 1
        tot[1] += rss
        tot[2] += cpu
        for k, rx in PAT:
            if rx.search(cmd):
                fam[k][0] += 1
                fam[k][1] += rss
                fam[k][2] += cpu
                if k in pids:
                    pids[k].append(p)
                if k in names:
                    m = APPEX.search(cmd)
                    n = m.group(1) if m else base(cmd)
                    names[k][n] = names[k].get(n, 0) + 1
        if cpu >= 20:
            hot.append('%s:%.0f' % (base(cmd), cpu))
    crash = [0, 0.0, 0, {}]
    for pid, ppid, rss, cpu, cmd in rows:
        b = prog(cmd)
        if CRASH.match(b):
            crash[0] += 1
            crash[1] += cpu
            crash[2] += 1 if pid in tree else 0
            crash[3][b] = crash[3].get(b, 0) + 1
    top = sorted(rows, key=lambda r: -r[3])[:5]
    page, v = vm()
    return {'kind': 's', 't': round(t, 1), 'o': round(t - t0, 1), 'roots': len(roots), 'n': tot[0],
            'rss_mb': round(tot[1] / 1024), 'cpu': round(tot[2]),
            'fam': {k: {'n': v2[0], 'rss_mb': round(v2[1] / 1024), 'cpu': round(v2[2])} for k, v2 in fam.items()},
            'names': {k: dict(sorted(v2.items())) for k, v2 in names.items() if v2},
            'pids': {k: sorted(v2) for k, v2 in pids.items()},
            'hot': sorted(hot)[:12],
            'host': {'n': len(rows), 'cpu': round(sum(r[3] for r in rows)),
                     'top': ['%s:%.0f' % (base(r[4]), r[3]) for r in top],
                     'crash': {'n': crash[0], 'cpu': round(crash[1]), 'in_tree': crash[2], 'names': crash[3]}},
            'vm': v, 'page': page, 'dt': round(time.time() - t, 2)}


def main():
    udid, ident, t0, out = sys.argv[1], sys.argv[2], float(sys.argv[3]), sys.argv[4]
    limit = float(sys.argv[5]) if len(sys.argv) > 5 else 9000.0
    parent = os.getppid()
    start = time.time()
    with open(out, 'a', encoding='utf-8') as f:
        head = {'kind': 'head', 'v': 2, 'id': ident, 'udid': udid, 'T0': t0, 't': round(start, 1), 'census_pid': os.getpid()}
        for k in ('hw.ncpu', 'hw.memsize', 'hw.pagesize', 'kern.osproductversion'):
            head[k] = run(['sysctl', '-n', k]).strip()
        f.write(json.dumps(head) + '\n')
        f.flush()
        while time.time() - start < limit and parent != 1 and os.getppid() == parent:
            s0 = time.time()
            try:
                f.write(json.dumps(sample(udid, t0)) + '\n')
                f.flush()
            except Exception as e:  # noqa: BLE001
                sys.stderr.write('sample at %.1f: %r\n' % (s0, e))
            time.sleep(max(0.0, 5 - (time.time() - s0)))


if __name__ == '__main__':
    try:
        main()
    except Exception as e:  # noqa: BLE001
        sys.stderr.write('census: %r\n' % (e,))
    sys.exit(0)
