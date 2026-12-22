#!/usr/bin/env python3
"""Render waveform PNGs from the VCD written by `make wave`.

    make wave
    python3 sim/plot_waveforms.py build/spi_top.vcd docs/waveforms

Needs matplotlib only.  Times in the figures are in ns (PCLK = 100 MHz).
"""
import sys
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

TOP = "spi_top_tb"


def load(path):
    head, body = open(path).read().split("$enddefinitions", 1)
    ids, scope = {}, []
    for line in head.splitlines():
        p = line.split()
        if not p:
            continue
        if p[0] == "$scope":
            scope.append(p[2])
        elif p[0] == "$upscope":
            scope.pop()
        elif p[0] == "$var" and scope == [TOP]:
            ids[p[3]] = (p[4], int(p[2]))
    sig = {name: [] for name, _ in ids.values()}
    t = 0
    for tok in body.split("\n"):
        tok = tok.strip()
        if not tok or tok.startswith("$"):
            continue
        if tok[0] == "#":
            t = int(tok[1:])
        elif tok[0] in "01xz" and tok[1:] in ids:
            sig[ids[tok[1:]][0]].append((t, int(tok[0]) if tok[0] in "01" else 0))
        elif tok[0] == "b":
            val, ident = tok[1:].split()
            if ident in ids:
                v = int(val, 2) if set(val) <= {"0", "1"} else 0
                sig[ids[ident][0]].append((t, v))
    return sig


def value_at(series, t):
    v = series[0][1]
    for ts, vv in series:
        if ts > t:
            break
        v = vv
    return v


def edges(series, kind):
    out, prev = [], series[0][1]
    for ts, v in series[1:]:
        if prev == 1 and v == 0 and kind == "fall":
            out.append(ts)
        if prev == 0 and v == 1 and kind == "rise":
            out.append(ts)
        prev = v
    return out


def draw_digital(ax, series, t0, t1, y, label, color):
    xs, ys = [t0 / 1000], [value_at(series, t0)]
    for ts, v in series:
        if t0 < ts <= t1:
            xs += [ts / 1000, ts / 1000]
            ys += [ys[-1], v]
    xs.append(t1 / 1000)
    ys.append(ys[-1])
    ax.plot(xs, [y + 0.7 * v for v in ys], color=color, lw=1.6, drawstyle="default")
    ax.text(t0 / 1000 - 4, y + 0.35, label, ha="right", va="center", fontsize=9)


def draw_bus(ax, series, t0, t1, y, label, color, fmt="{:02X}"):
    pts = [t0] + [ts for ts, _ in series if t0 < ts < t1] + [t1]
    for a, b in zip(pts, pts[1:]):
        v = value_at(series, a)
        xa, xb = a / 1000, b / 1000
        ax.fill([xa, xb, xb, xa], [y, y, y + 0.7, y + 0.7], color=color, alpha=0.18, lw=0)
        ax.plot([xa, xb], [y, y], color=color, lw=1.2)
        ax.plot([xa, xb], [y + 0.7, y + 0.7], color=color, lw=1.2)
        if xb - xa > 14:
            ax.text((xa + xb) / 2, y + 0.35, fmt.format(v), ha="center", va="center", fontsize=8)
    ax.text(t0 / 1000 - 4, y + 0.35, label, ha="right", va="center", fontsize=9)


def style(ax, t0, t1, rows, title):
    ax.set_xlim(t0 / 1000, t1 / 1000)
    ax.set_ylim(-0.5, rows * 1.1 + 0.2)
    ax.set_yticks([])
    ax.set_xlabel("time (ns)")
    ax.set_title(title, fontsize=11, loc="left", fontweight="bold")
    for s in ("top", "right", "left"):
        ax.spines[s].set_visible(False)
    ax.grid(axis="x", color="#dddddd", lw=0.6)


def transfer_figure(sig, ss_fall, out, title, signals, pre=130, post=60, dur_ns=None):
    t0 = ss_fall - pre * 1000
    ss_rise = [e for e in edges(sig["ss"], "rise") if e > ss_fall][0]
    t1 = ss_rise + post * 1000
    fig, ax = plt.subplots(figsize=(11, 0.62 * len(signals) + 1.3))
    y = len(signals) * 1.1 - 1.1
    for kind, name, label, color in signals:
        (draw_digital if kind == "d" else draw_bus)(ax, sig[name], t0, t1, y, label, color)
        y -= 1.1
    style(ax, t0, t1, len(signals), title)
    fig.subplots_adjust(left=0.13, right=0.98, top=0.88, bottom=0.2)
    fig.savefig(out, dpi=170, facecolor="white")
    plt.close(fig)


def main(vcd, outdir):
    sig = load(vcd)
    falls = edges(sig["ss"], "fall")
    # run order in spi_top_tb: 4 modes x 2 bit orders x 3 divisors (4, 6, 8)
    def idx(mode, lsb, div):
        return (mode * 2 + lsb) * 3 + div

    c = {"apb": "#2a6fdb", "spi": "#d1495b", "io": "#2e8b57", "clk": "#555555"}
    # 1. APB write -> one SPI byte, mode 0, MSB first, divisor 4, TX A6 / RX 93
    transfer_figure(
        sig, falls[idx(0, 0, 0)], f"{outdir}/01_apb_write_to_spi_byte.png",
        "APB write to the data register starts one SPI byte  (mode 0, MSB first, divisor 4, TX 0xA6, RX 0x93)",
        [("d", "PCLK", "PCLK", c["clk"]), ("d", "PSEL", "PSEL", c["apb"]), ("d", "PENABLE", "PENABLE", c["apb"]),
         ("d", "PREADY", "PREADY", c["apb"]), ("b", "PADDR", "PADDR", c["apb"]), ("b", "PWDATA", "PWDATA", c["apb"]),
         ("d", "ss", "ss (active low)", c["spi"]), ("d", "sclk", "sclk", c["spi"]),
         ("d", "mosi", "mosi", c["io"]), ("d", "miso", "miso", c["io"])],
        pre=130, post=40)
    # 2. The four SPI modes
    fig, axes = plt.subplots(4, 1, figsize=(11, 8.4), sharex=False)
    for m, ax in enumerate(axes):
        f = falls[idx(m, 0, 0)]
        r = [e for e in edges(sig["ss"], "rise") if e > f][0]
        t0, t1 = f - 30000, r + 30000
        rows = [("d", "ss", "ss", c["spi"]), ("d", "sclk", "sclk", c["spi"]),
                ("d", "mosi", "mosi", c["io"]), ("d", "miso", "miso", c["io"])]
        y = 3 * 1.1
        for kind, name, label, color in rows:
            (draw_digital if kind == "d" else draw_bus)(ax, sig[name], t0, t1, y, label, color)
            y -= 1.1
        style(ax, t0, t1, 4, f"Mode {m}: CPOL={m >> 1}, CPHA={m & 1}  (MSB first, divisor 4, TX 0xA6, RX 0x93)")
    fig.subplots_adjust(left=0.08, right=0.98, top=0.96, bottom=0.07, hspace=0.75)
    fig.savefig(f"{outdir}/02_spi_modes_cpol_cpha.png", dpi=170, facecolor="white")
    plt.close(fig)
    # 3. Baud rate divisor
    fig, axes = plt.subplots(3, 1, figsize=(11, 6.2))
    for k, (ax, div) in enumerate(zip(axes, (4, 6, 8))):
        f = falls[idx(0, 0, k)]
        r = [e for e in edges(sig["ss"], "rise") if e > f][0]
        t0, t1 = f - 30000, r + 30000
        y = 1.1
        for name, label, color in (("ss", "ss", c["spi"]), ("sclk", "sclk", c["spi"])):
            draw_digital(ax, sig[name], t0, t1, y, label, color)
            y -= 1.1
        style(ax, t0, t1, 2, f"BaudRateDivisor = {div}:  SCLK = PCLK / {div}, ss low for 8 x {div} = {8 * div} PCLK cycles")
    fig.subplots_adjust(left=0.08, right=0.98, top=0.95, bottom=0.08, hspace=0.9)
    fig.savefig(f"{outdir}/03_baud_rate_divisors.png", dpi=170, facecolor="white")
    plt.close(fig)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
