from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyArrowPatch, FancyBboxPatch
from matplotlib.path import Path as MplPath

W, H = 9.55, 7.20
BOX_W = 2.65
ROW_H = 0.195
HEADER_H = 0.31
PAD_B = 0.08
FONT = "DejaVu Sans"

T = {
    "GoiTap": (0.35, 6.8025, [("PK", "MaGoi"), ("", "TenGoi"), ("", "ThoiHan"), ("", "Gia"), ("", "MoTa")]),
    "HoiVien": (0.35, 5.1875, [("PK", "MaHV"), ("", "HoTen"), ("", "NgaySinh"), ("", "GioiTinh"), ("", "SDT"), ("", "Email"), ("", "NgayDangKy")]),
    "HuanLuyenVien": (0.35, 3.1825, [("PK", "MaHLV"), ("", "HoTen"), ("", "SDT"), ("", "Email"), ("", "ChuyenMon")]),
    "PhongTap": (0.35, 1.5675, [("PK", "MaPhong"), ("", "TenPhong"), ("", "SucChua"), ("", "MoTa")]),
    "DangKyGoiTap": (3.42, 6.8025, [("PK", "MaDK"), ("FK", "MaHV"), ("FK", "MaGoi"), ("", "NgayBatDau"), ("", "NgayKetThuc")]),
    "LichTap": (3.42, 3.28, [("PK", "MaLich"), ("FK", "MaHV"), ("FK", "MaHLV"), ("FK", "MaPhong"), ("", "NgayTap"), ("", "GioBatDau")]),
    "HoaDon": (6.49, 6.90, [("PK", "MaHD"), ("FK", "MaDK"), ("", "NgayLap"), ("", "TongTien"), ("", "TrangThai"), ("", "GhiChu")]),
    "ThanhToan": (6.49, 4.96, [("PK", "MaTT"), ("FK", "MaHD"), ("", "NgayThanhToan"), ("", "SoTien"), ("", "PhuongThuc")]),
}


def box_height(rows):
    return HEADER_H + len(rows) * ROW_H + PAD_B


def draw_table(ax, name, x, top, rows):
    h = box_height(rows)
    body = FancyBboxPatch(
        (x, top - h), BOX_W, h,
        boxstyle="round,pad=0,rounding_size=0.06",
        linewidth=1.15, edgecolor="#334155", facecolor="#ffffff", zorder=2,
    )
    ax.add_patch(body)
    head = FancyBboxPatch(
        (x, top - HEADER_H), BOX_W, HEADER_H,
        boxstyle="round,pad=0,rounding_size=0.06",
        linewidth=0, facecolor="#1e3a5f", zorder=3,
    )
    head.set_clip_path(body)
    ax.add_patch(head)
    ax.text(
        x + BOX_W / 2, top - HEADER_H / 2 + 0.005, name,
        ha="center", va="center", color="white", fontsize=13.4,
        fontweight="bold", family=FONT, zorder=4,
    )
    for i, (mark, attr) in enumerate(rows):
        yc = top - HEADER_H - (i + 0.5) * ROW_H
        if mark:
            color = "#b45309" if mark == "PK" else "#1d4ed8"
            ax.text(
                x + 0.13, yc, mark, ha="left", va="center", color=color,
                fontsize=9.7, fontweight="bold", family=FONT, zorder=4,
            )
        ax.text(
            x + 0.50, yc, attr, ha="left", va="center", color="#111827",
            fontsize=11.7, family=FONT, zorder=4,
        )
    return h


def main():
    fig = plt.figure(figsize=(W, H), dpi=240, facecolor="white")
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_xlim(0, W)
    ax.set_ylim(0, H)
    ax.set_aspect("equal")
    ax.axis("off")

    for name, (x, top, rows) in T.items():
        draw_table(ax, name, x, top, rows)

    arrow_kw = dict(
        arrowstyle="-|>", mutation_scale=11.5, lw=1.45,
        color="#2563eb", shrinkA=0, shrinkB=0, zorder=5,
    )
    arrows = [
        ((3.00, 6.12), (3.42, 6.12)),
        ((3.00, 5.07), (3.42, 5.72)),
        ((6.07, 6.12), (6.49, 6.12)),
        ((7.815, 5.34), (7.815, 4.96)),
        ((3.00, 3.70), (3.42, 2.85)),
        ((3.00, 2.50), (3.42, 2.50)),
    ]
    for a, b in arrows:
        ax.add_patch(FancyArrowPatch(a, b, **arrow_kw))

    path = MplPath(
        [(3.00, 0.9825), (4.65, 0.9825), (4.65, 1.72)],
        [MplPath.MOVETO, MplPath.LINETO, MplPath.LINETO],
    )
    ax.add_patch(FancyArrowPatch(path=path, **arrow_kw))

    lx, ly = 6.59, 1.50
    ax.text(lx, ly + 0.26, "PK", color="#b45309", fontsize=10.6, fontweight="bold", family=FONT, ha="left", va="center")
    ax.text(lx + 0.33, ly + 0.26, "Khóa chính", color="#111827", fontsize=10.6, family=FONT, ha="left", va="center")
    ax.text(lx, ly, "FK", color="#1d4ed8", fontsize=10.6, fontweight="bold", family=FONT, ha="left", va="center")
    ax.text(lx + 0.33, ly, "Khóa ngoại", color="#111827", fontsize=10.6, family=FONT, ha="left", va="center")
    ax.add_patch(FancyArrowPatch((lx, ly - 0.25), (lx + 0.28, ly - 0.25), **arrow_kw))
    ax.text(lx + 0.38, ly - 0.25, "FK tham chiếu đến PK", color="#111827", fontsize=10.6, family=FONT, ha="left", va="center")

    out = Path(__file__).resolve().parent.parent / "assets" / "schema_diagram.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(out, dpi=240, facecolor="white", edgecolor="none")
    plt.close(fig)


if __name__ == "__main__":
    main()
