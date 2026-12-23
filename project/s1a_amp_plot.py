import numpy as np
import matplotlib.pyplot as plt
import rioxarray as rxr
import xarray as xr

from pathlib import Path
from matplotlib.colors import LinearSegmentedColormap, TwoSlopeNorm, Normalize


def prep_amp(data, band=1, factor=10):
    sigma=data.sel(band=band)
    sigma=sigma.where(
        np.isfinite(sigma) & (sigma > 0)
    )

    sigma=sigma.coarsen(
        x=factor,
        y=factor,
        boundary='trim'
    ).mean()

    amplitude=np.sqrt(sigma)
    amplitude_db= 20 * np.log10(amplitude)

    return amplitude_db.compute()


def plot_obs(data, date, pol="VH", vmin=-28, vmax=-8)->None:

    fig, ax=plt.subplots(
        figsize=(12, 16),
        facecolor='#05070a'
    )

    ax.set_facecolor('#05070a')

    cmap=plt.colormaps['gray'].copy()
    cmap.set_bad('#05070a')

    im=ax.imshow(
        data.values,
        cmap=cmap,
        norm=Normalize(vmin=vmin,vmax=vmax),
        interpolation='nearest'
    )

    ax.set_title(
        'Beni / BOLIVIA',
        fontsize=22,
        fontweight='bold',
        color='white',
        loc='left',
        pad=32
    )

    ax.text(

    )

    ax.set_axis_off()

    cb=fig.colorbar(
        im,
        ax=ax,
        orientation='horizontal',
        shrink=0.85,
        pad=0.025,
        aspect=40,
        extend='both'
    )

    cb.set_label(
        f'{pol} Backscatter (dB)',
        color='white'
    )

    cb.ax.tick_params(colors='white')
    cb.outline.set_visible(False)

    plt.savefig(
        f"ben_{pol}_{data.replace(' ', '_')}.png",
        dpi=300,
        bbox_inches="tight",
        facecolor=fig.get_facecolor()
    )


def plot_delta()->None:
    iceye_amp = LinearSegmentedColormap.from_list(
        "iceye_amp",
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

    iceye_amp.set_bad("#6b6b6b")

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
        cmap=iceye_amp,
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
        "./project/beni_iceye_amp_style.png",
        dpi=300,
        bbox_inches="tight",
        facecolor=fig.get_facecolor()
    )


if __name__ == 'main':

    data_dir=Path('./esa_sentinel_1_grd/processed_gpf')

    chunks={'x':2048, 'y':2048}


    """Read obs made pre- & post-fire season"""
    pre=rxr.open_rasterio(
        data_dir / 'S1A_20240608_VV_VH.tif',
        masked=True,
        chunks=chunks,
    )
    post=rxr.open_rasterio(
        data_dir / 'S1A_20241006_VV_VH.tif',
        masked=True,
        hunks=chunks,
    )
    pre, post=xr.align(pre,post, join='inner')


    """SNAP Processing log reported that ['Sigma0_VH', 'Sigma0_VV'], that means Band 1 (VH), Band 2 (VV)"""


    """Changes between observation made pre & post-fire season"""
    delta=rxr.open_rasterio(
            data_dir / 'S1A_2024_Jun_Oct_delta_dB_VV_VH.tif',
            masked=True,
            chunks={'x':2048, 'y':2048}
    )

    """Preparation block"""
    pre_vh=prep_amp(pre, band=1)
    pre_vv=prep_amp(pre, band=2)

    post_vh=prep_amp(post, band=1)
    post_vv=prep_amp(post, band=2)


    plot_obs(pre_vh, '08 JUN 2024', 'VH', -28, -8)
    plot_obs(pre_vv, '08 JUN 2024', 'VV', -22, 0)

    plot_obs(post_vh, '06 OCT 2024', 'VH', -28, -8)
    plot_obs(post_vv, '06 OCT 2024', 'VV', -22, 0)

    """Side_by_Side Comparison"""
    fig, axes = plt.subplots(
    2, 2,
    figsize=(14, 19),
    facecolor="#05070a"
)

    datasets = [
        (pre_vh,  "VH  |  08 JUN 2024", -28, -8),
        (post_vh, "VH  |  06 OCT 2024", -28, -8),
        (pre_vv,  "VV  |  08 JUN 2024", -22, 0),
        (post_vv, "VV  |  06 OCT 2024", -22, 0)
    ]

    cmap = plt.colormaps["gray"].copy()
    cmap.set_bad("#05070a")

    for ax, (data, title, vmin, vmax) in zip(
        axes.flat, datasets
    ):
        ax.imshow(
            data.values,
            cmap=cmap,
            vmin=vmin,
            vmax=vmax,
            interpolation="nearest"
        )

        ax.set_title(
            title,
            color="white",
            fontsize=14,
            loc="left"
        )

        ax.set_axis_off()

    fig.suptitle(
        "BENI  /  BOLIVIA\n"
        "SENTINEL-1A BACKSCATTER",
        color="white",
        fontsize=20,
        fontweight="bold"
    )

    plt.tight_layout()

    plt.savefig(
        "beni_amplitude_comparison.png",
        dpi=300,
        bbox_inches="tight",
        facecolor=fig.get_facecolor()
    )

