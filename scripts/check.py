"""Compare two trusted Neovim configurations with the same installed plugins."""
import argparse
from contextlib import contextmanager
import os
from pathlib import Path
import shutil
from statistics import median
import subprocess as sp
import tempfile
import time

import pynvim

FILES = {
    "": "",
    "test.cpp": "int answer() { return 42; }\nint main() { return answer(); }\n",
    "test.py": "def main():\n    print(42)\n",
    "test.go": "package main\nfunc main() {}\n",
    "test.md": "# Title\n\n- [ ] item\n\n```cpp\nint main() {}\n```\n",
    "test.html": "<main>Hello</main>\n",
    "test.txt": "alphaOne betaTwo\nhello\nworld\nmore\nlast\n",
    "go.mod": "module example.test/check\n\ngo 1.22\n",
    "package.json": "{}\n",
}


@contextmanager
def editor(config, name):
    os.environ["XDG_CONFIG_HOME"] = str(config)
    os.environ["XDG_STATE_HOME"] = str(config / "state")
    os.environ["XDG_CACHE_HOME"] = str(config / "cache")
    started = time.perf_counter()
    n = pynvim.attach("child", argv=["nvim", "--embed", "-i", "NONE", "-n"] + ([name] if name else []))
    try:
        n.ui_attach(110, 32, rgb=True)
        if not n.exec_lua("return vim.v.vim_did_enter == 1"):
            raise RuntimeError("startup incomplete")
        yield n, (time.perf_counter() - started) * 1000
        if n.eval("v:errmsg"):
            raise RuntimeError(n.eval("v:errmsg"))
    finally:
        try:
            n.command("qa!")
        except (EOFError, BrokenPipeError):
            pass
        n.close()


def sample(config, name):
    with editor(config, name) as (n, startup):
        time.sleep(.32)
        rss = int(sp.check_output(["ps", "-o", "rss=", "-p", str(n.eval("getpid()"))])) / 1024
        heap, loaded = n.exec_lua('collectgarbage(); return {collectgarbage("count")/1024,require("lazy").stats().loaded}')
        start = time.perf_counter()
        n.input("ix")
        for _ in range(100):
            if n.exec_lua('return vim.fn.mode()=="i" and vim.api.nvim_get_current_line():sub(1,1)=="x"'):
                return startup, rss, heap, loaded, (time.perf_counter()-start)*1000
            time.sleep(.002)
        raise RuntimeError("first input lost")


def keys(n, sequence):
    n.input(sequence)
    time.sleep(.18)


def screen(n):
    # Compare text and RGB attributes, ignoring process-specific highlight IDs.
    return n.exec_lua("""
        require('lualine').refresh({force=true})
        vim.cmd('redraw!')
        local grid = {}
        for row=0,31 do
            for col=0,109 do
                local cell=vim.api.nvim__inspect_cell(1,row,col)
                grid[#grid+1]={cell[1],cell[2]}
            end
        end
        return grid
    """)


def smoke(config):
    frames = {}
    with editor(config, "test.txt") as (n, _):
        time.sleep(.35)
        n.exec_lua("vim.api.nvim__inspect_cell(1,0,0)")
        frames["normal"] = screen(n)
        keys(n, "Go")
        for char in "alph":
            keys(n, char)
        if not n.exec_lua('return require("cmp").visible()'):
            raise RuntimeError("completion did not appear on first insert")
        frames["completion"] = screen(n)
        keys(n, "<Tab><CR>")
        if n.current.line != "alphaOne":
            raise RuntimeError("completion selection failed")
        keys(n, "<Esc>")
        n.command("edit!")
        for sequence, count, closed in [
            ("ggzf2j", 1, 1), (":vs<CR>", 2, 1), ("zo", 2, -1), ("zc", 2, 1),
            ("<Tab>n<CR>", 3, 1), (":e<CR>", 3, 1),
        ]:
            keys(n, sequence)
            folds = n.exec_lua("""
                return vim.tbl_map(function(w) return vim.api.nvim_win_call(w,
                  function() return vim.fn.foldclosed(1) end) end, vim.fn.win_findbuf(vim.api.nvim_get_current_buf()))
            """)
            if folds != [closed] * count:
                raise RuntimeError(f"{sequence}: {folds}")
            frames[sequence] = screen(n)
        keys(n, ":tabonly<CR>")
        keys(n, ":only<CR>")
        keys(n, "zi")
    with editor(config, "test.txt") as (n, _):
        time.sleep(.25)
        n.command("set foldenable")
        if n.eval("foldlevel(1)") != 1:
            raise RuntimeError("fold not restored")
        keys(n, "zE")
        keys(n, ":e<CR>")
        if n.eval("foldlevel(1)") != 0:
            raise RuntimeError("fold deletion not persisted")
    return frames


def relocation(config):
    """Exercise edits while Neovim is closed, including a removed sibling."""
    file = Path("relocate.txt")
    file.write_text("outer {\n  inner {\n    value\n  }\n  tail\n}\ngone {\n  old\n}\n")
    with editor(config, str(file)) as (n, _):
        for command in ("2,4fold", "1,6fold", "7,9fold", "normal! ggzo"):
            n.command(command)
    file.write_text("new line\nouter {\n  inner {\n    value\n    extra\n  }\n  tail\n}\n")
    with editor(config, str(file)) as (n, _):
        actual = n.eval("[foldlevel(1),foldlevel(2),foldclosed(2),foldlevel(3),foldclosed(3),foldclosedend(3),foldlevel(8)]")
        if actual != [0, 1, -1, 2, 3, 6, 1]:
            raise RuntimeError(f"nested folds moved incorrectly: {actual}")

    block = "duplicate {\n  value\n}\n"
    file = Path("duplicate.txt")
    file.write_text(block)
    with editor(config, str(file)) as (n, _):
        n.command("1,3fold")
    file.write_text(block * 2)
    with editor(config, str(file)) as (n, _):
        if n.eval("foldlevel(1) + foldlevel(4)"):
            raise RuntimeError("ambiguous fold assigned to a duplicate")


def fold_cost(config, folded):
    # Instrument only the temporary child. Count writes made by :mkview and writefile().
    with editor(config, "test.txt") as (n, _):
        time.sleep(.32)
        return n.exec_lua("""
            vim.cmd('normal! zE')
            if ... then vim.cmd('1,3fold') end
            local cmd, write = vim.cmd, vim.fn.writefile
            local writes = 0
            vim.cmd = setmetatable({}, {__index=cmd, __call=function(_, s)
                if type(s)=='string' and s:find('mkview!',1,true) then writes=writes+1 end
                return cmd(s)
            end})
            vim.fn.writefile = function(data,file,...)
                if file:find('/manual-folds/',1,true) then writes=writes+1 end
                return write(data,file,...)
            end
            -- Separate the first changed save from repeated, unchanged saves.
            vim.api.nvim_exec_autocmds('BufWinLeave', {group='PersistManualFolds',buffer=0})
            local initial = writes
            writes = 0
            local times={}
            for i=1,21 do
                local start=vim.uv.hrtime()
                vim.api.nvim_exec_autocmds('BufWinLeave', {group='PersistManualFolds',buffer=0})
                times[i]=(vim.uv.hrtime()-start)/1e6
            end
            vim.cmd, vim.fn.writefile = cmd, write
            table.sort(times)
            return {times[11],writes,initial}
        """, folded)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rotate", action="store_true", help="on success, mark HEAD^ as the only previous version")
    parser.add_argument("ref", nargs="?", help="trusted baseline commit or tag")
    parser.add_argument("--runs", type=int, default=7)
    parser.add_argument("--max-regression", type=float, default=15, help="startup and RSS tolerance in percent")
    args = parser.parse_args()
    if args.runs < 1:
        parser.error("at least one measured run required")
    repo = Path.cwd()
    if args.rotate and args.ref:
        parser.error("--rotate uses HEAD^")
    args.ref = args.ref or ("HEAD^" if args.rotate else "backup/previous")
    head = sp.check_output(["git", "rev-parse", "HEAD"], text=True).strip()
    def verify_checkout():
        if sp.check_output(["git","status","--porcelain"], cwd=repo) or head != sp.check_output(
                ["git","rev-parse","HEAD"],cwd=repo,text=True).strip():
            raise SystemExit("rotation requires an unchanged, clean commit")
    if args.rotate:
        verify_checkout()
    with tempfile.TemporaryDirectory(prefix="nvim-check-") as tmp:
        root = Path(tmp).resolve()
        before, after = root/"before", root/"after"
        (before/"nvim").mkdir(parents=True)
        rev = sp.check_output(["git","rev-parse","--verify","--end-of-options",args.ref+"^{commit}"],text=True).strip()
        archive = sp.check_output(["git","archive",rev])
        sp.run(["tar","-xf","-","-C",before/"nvim"],input=archive,check=True)
        shutil.copytree(repo,after/"nvim",ignore=shutil.ignore_patterns(".git"))
        if (before/"nvim/lazy-lock.json").read_bytes() != (after/"nvim/lazy-lock.json").read_bytes():
            raise SystemExit("different plugin locks, refusing an inconsistent comparison")
        project = root/"project"
        project.mkdir()
        os.chdir(project)
        for name, content in FILES.items():
            if name:
                Path(name).write_text(content)
        a, b = smoke(before), smoke(after)
        for key in a:
            diff = [i for i,(x,y) in enumerate(zip(a[key],b[key])) if x!=y]
            if diff:
                i = diff[0]
                raise SystemExit(f"{key}: {len(diff)} changed cells, first at {divmod(i,110)}: {a[key][i]} -> {b[key][i]}")
        relocation(after)
        print("UI, completion, fold sync, persistence and relocation passed", flush=True)
        failures = []
        for folded in (False, True):
            x, y = [fold_cost(c, folded) for c in (before, after)]
            if y[1] > x[1] or y[2] > (2 if folded else 0):
                failures.append(("folded" if folded else "unfolded","writes"))
            print(f"folded={folded}: save ms {x[0]:.3f}->{y[0]:.3f}, first writes {x[2]}->{y[2]}, writes/21 repeats {x[1]}->{y[1]}",flush=True)
        print("before -> after    startup ms     RSS MiB     Lua MiB    plugins    first key ms")
        for name in ("", "test.cpp","test.py","test.go","test.md","test.html"):
            results = {before:[],after:[]}
            for i in range(args.runs+1):
                for config in list(results)[::(-1)**i]:
                    row = sample(config, name)
                    if i:
                        results[config].append(row)
            old,new = ([median(v) for v in zip(*rows)] for rows in results.values())
            print(f"{name or 'empty':10}", "  ".join(f"{x:.2f}->{y:.2f}" for x,y in zip(old,new)),flush=True)
            if new[4] > old[4] + 5:
                failures.append((name or "empty", "first input >5 ms slower"))
            for j, metric in enumerate(("startup","RSS")):
                if new[j] > old[j]*(1+args.max_regression/100):
                    failures.append((name or "empty", metric))
        if failures:
            raise SystemExit(f"regressions: {failures}")
        os.chdir(repo)
        if args.rotate:
            verify_checkout()
            sp.run(["git","update-ref","refs/tags/backup/previous",rev],check=True)
            print("backup/previous",rev)


if __name__ == "__main__":
    main()
