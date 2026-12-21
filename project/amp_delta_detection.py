import numpy as py
import matplotlib.pyplot as plt
import rioxarray as rxr
import xarray as xr

from pathlib import Path
from matplotlib.colors import LinearSegmentedColormap, TwoSlopeNorm

data_dir=Path('./esa_sentinel_1_grd/processed_sar')

#pre=rxr.open_rasterio()
#post=rxr.open_rasterio()
#pre, post=xr.align(pre,post, join='inner')

delta=rxr.open_rasterio(
        data_dir / 'S1A_2024_Jun_Oct_delta_dB_VV_VH.tif',
        masked=True,
        chunks={'x':2048, 'y':2048}
)

iceye = LinearSegmentedColormap.from_list(
    "iceye",
    [
        "#ffb4a2",
        "#ff3020",
        "#970d12",
        "#30080c",
        "#05070a",
        "#03252e",
        "#007f9b",
        "#00eaff",
        "#c0ffff"
    ],
    N=256
)

iceye.set_bad("#05070a")

norm = TwoSlopeNorm(
    vmin=-6,
    vcenter=0,
    vmax=6
)

vh = (
    delta.sel(band=2)
    .coarsen(x=10, y=10, boundary="trim")
    .mean()
    .compute()
)

fig, ax = plt.subplots(
    figsize=(12, 16),
    facecolor="#05070a"
)

ax.set_facecolor("#05070a")

im = ax.imshow(
    vh.values,
    cmap=iceye,
    norm=norm,
    interpolation="nearest"
)

ax.set_axis_off()

ax.set_title(
    "BENI  /  BOLIVIA",
    fontsize=20,
    fontweight="bold",
    color="white",
    loc="left",
    pad=30
)

ax.text(
    0, 1.008,
    "SENTINEL-1A   |   VH BACKSCATTER CHANGE   |   08 JUN — 06 OCT 2024",
    transform=ax.transAxes,
    color="#a4acb7",
    fontsize=10
)

cb = fig.colorbar(
    im,
    ax=ax,
    orientation="horizontal",
    shrink=0.75,
    pad=0.025,
    aspect=40,
    extend="both"
)

cb.set_label("Δ VH (dB)", color="white")
cb.ax.tick_params(colors="white")
cb.outline.set_visible(False)

plt.savefig(
    "./project/beni_iceye_style.png",
    dpi=300,
    bbox_inches="tight",
    facecolor=fig.get_facecolor()
)

plt.show()
