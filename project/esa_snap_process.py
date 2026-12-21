import gc
import time
import numpy as np
import xarray as xr
import rioxarray as rxr
#from shapely.geometry import box

#WKTReader=jpy.get_type('org.locationtech.jts.io.WKTReader')
#aoi=()
#aoi_geometry=WKTReader().read(box(*aoi).wkt)

from pathlib import Path
from esa_snappy import ProductIO, GPF, HashMap, jpy


Integer=jpy.get_type("java.lang.Integer")
Runtime=jpy.get_type("java.lang.Runtime")
File=jpy.get_type("java.io.File")
ProgressMonitor=jpy.get_type("com.bc.ceres.core.ProgressMonitor")


runtime=Runtime.getRuntime()

print(f"Maximum heap: {runtime.maxMemory() / 1024**3:.2f} GB")
print(f"Allocated heap: {runtime.totalMemory() / 1024**3:.2f} GB")
print(f"Free heap: {runtime.freeMemory() / 1024**3:.2f} GB")

data_dir=Path("./esa_sentinel_1_grd/sentinel1_downloads")
output_dir=Path("./esa_sentinel_1_grd/gpf_test")
output_dir.mkdir(parents=True, exist_ok=True)

acquisitions={
    "20240608": ["BE87", "A35B", "4BEA"],
    "20241006": ["0773", "F476", "4FE9"],
}


files_by_date={}


for date, suffixes in acquisitions.items():
    files=sorted(
        file
        for file in data_dir.glob(f'S1A_IW_GRDH_1SDV_{date}*.SAFE.zip')
        if any(
            file.name.endswith(f"_{suffix}.SAFE.zip")
            for suffix in suffixes
        )
    )
    if len(files) !=3:
        raise ValueError(f'{date}: expected 3 slices, found {len(files)}')

    files_by_date[date]=files

    print(date)
    for file in files:
        print(" ", file.name)


def snap_operator(operator, source, **kwargs):
    parameters=HashMap()
    for key, value in kwargs.items():
        if type(value) is int:
            value=Integer(value)
        parameters.put(key, value)
    return GPF.createProduct(operator, parameters, source)


def check_memory():
    runtime=Runtime.getRuntime()
    gb=1024**3

    print(f'Maximum: {runtime.maxMemory()/gb:.2f} GiB')
    print(f'Allocated: {runtime.totalMemory()/gb:.2f} GiB')
    print(f'Used: {(runtime.totalMemory()-runtime.freeMemory())/gb:.2f} GiB')
    print(f'Free: {runtime.freeMemory()/gb:.2f} GiB')


def preprocess(file, products:list):

    print(f'Reading {file.name}', flush=True)

    #sources=[]

    product=ProductIO.readProduct(str(file.resolve()))

    if product is None:
        raise RuntimeError(f'Cannot read {file}')

    # for file in files:
    #     print(f'Reading {file.name}', flush=True)

    #     product=ProductIO.readProduct(str(file.resolve()))

    #     if product is None:
    #         raise RuntimeError(f'Cannot read {file}')

    products.append(product)

    # Apply orbit-file
    orbit = snap_operator(
        'Apply-Orbit-File',
        product
    )
    products.append(orbit)


    # Thermal noise remove before slice assembly
    denoised=snap_operator(
        'ThermalNoiseRemoval',
        orbit
    )
    products.append(denoised)


    # source_array=jpy.array(
    #     'org.esa.snap.core.datamodel.Product',
    #     sources
    # )

    # print('Assembling slices...', flush=True)

    # assembled=GPF.createProduct(
    #     'SliceAssembly',
    #     HashMap(),
    #     source_array
    # )
    # products.append(assembled)

    # print(
    #     'Assembled dimensions: ',
    #     assembled.getSceneRasterWidth(),
    #     assembled.getSceneRasterHeight()
    # )

    calibrated = snap_operator(
        'Calibration',
        denoised,
        outputSigmaBand=True,
        selectedPolarisations='VV,VH'
    )
    products.append(calibrated)

    filtered = snap_operator(
        'Speckle-Filter',
        calibrated,
        filter='Lee',
        filterSizeX=5,
        filterSizeY=5
    )
    products.append(filtered)

    corrected = snap_operator(
        "Terrain-Correction",
        filtered,
        demName="SRTM 1Sec HGT",
        pixelSpacingInMeter=10.0,
        mapProjection="EPSG:32720",
        alignToStandardGrid=True
    )
    products.append(corrected)

    check_memory()

    return corrected


# for date, files in files_by_date.items():
#     start=time.perf_counter()
#     products=[]

#     output=output_dir / f'S1A_{date}_VV_VH.tif'

#     if output.exists():
#         print(f'Skipping completed acquisition {date}')
#         continue

#     print(f'\nProcessing {date}', flush=True)

#     try:
#         processed=preprocess(files, products)

#         print('Output bands:', list(processed.getBandNames()))
#         print('Writing GeoTIFF...', flush=True)

#         temporary=output.with_suffix('.partial.tif')

#         ProductIO.writeProduct(
#             processed, 
#             str(temporary.resolve()),
#             "GeoTIFF-BigTIFF"
#         )

#         temporary.replace(output)

#         elapsed=(time.perf_counter() - start) / 60

#         print(f'Completed {date} in {elapsed:.2f} minutes')

#     finally:
#         for product in reversed(products):
#             product.dispose()
        
#         products.clear()
#         gc.collect()


def process_acquisitions():

    for date, files in files_by_date.items():

        for file in files:
            start=time.perf_counter()
            products=[]

            suffix=file.name.split('_')[-1].split('.')[0]

            output=output_dir / f'S1A_{date}_{suffix}.tif'
            temporary=output.with_suffix('.partial.tif')

            if output.exists():
                print(f"Skipping {output.name}")
                continue

            print(f"\nProcessing {date} | {suffix}", flush=True)

            try:
                processed=preprocess(file, products)

                print("Bands:", list(processed.getBandNames()))
                print("Writing GeoTIFF...", flush=True)

                GPF.writeProduct(
                    processed,
                    str(temporary.resolve()),
                    "GeoTIFF-BigTIFF",
                    False,
                    ProgressMonitor.NULL
                )

                temporary.replace(output)

                elapsed_min=(time.perf_counter()-start) / 60

                print(f'Completed in {elapsed_min:.2f} minutes')
            
            finally:
                for product in reversed(products):
                    product.dispose()

                products.clear()
                gc.collect()


def plot_coverage():
    import rasterio
    import matplotlib.pyplot as plt

    fig, axes=plt.subplots(2, 3, figsize=(15,9))

    for row, (date, suffixes) in enumerate(acquisitions.items()):

        for col, suffix in enumerate(suffixes):

            file=output_dir / f'S1A_{date}_{suffix}.tif'

            with rasterio.open(file) as src:
                data=src.read(
                    out_shape=(src.count, src.height // 30, src.width // 30),
                    masked=True
                ).filled(np.nan)

                valid=(
                    np.isfinite(data) & (data > 0)
                ).all(axis=0)

                ax=axes[row, col]

                ax.imshow(
                    valid,
                    cmap='gray',
                    interpolation='nearest',
                    vmin=0,
                    vmax=1,
                )

                ax.set_title(
                    f'{date} | {suffix}\n'
                    f'Valid: {valid.mean()*200:.2f}%'
                )

                ax.axis('off')

    plt.tight_layout()
    plt.savefig(output_dir / 'coverage_check.png', dpi=200)
    plt.show()


# def calculate_changes()-> None:
#     from dask.diagnostics import ProgressBar
#     from dask.utils import SerializableLock
    
#     # pre_file=output_dir/'S1A_20240608_VV_VH.tif'
#     # post_file=output_dir/'S1A_20241006_VV_VH.tif'
#     delta_file=output_dir / 'S1A_2024_Jun_Oct_delta_dB_VV_VH.tif'

#     chunks={'x':2048, 'y':2048}

#     with(
#         rxr.open_rasterio(pre_file, masked=True, chunks=chunks)as pre, 
#         rxr.open_rasterio(post_file, masked=True, chunks=chunks) as post,
#     ):

#         # print(f'Pre-Fire CRS: {pre.rio.crs}, Post-Fire CRS: {post.rio.crs}')
#         # print(f'Pre-Fire Resolution: {post.rio.resolution()}, Post-Fire Resolution: {post.rio.resolution()}')

#         if pre.rio.crs != post.rio.crs:
#             raise ValueError('CRS mismatch')

#         if not np.allclose(pre.rio.resolution(), post.rio.resolution()):
#             raise ValueError('Resolution mismatch')

#         if pre.attrs.get('long_name') != post.attrs.get('long_name'):
#             raise ValueError('Band order mismatch')

#         pre, post=xr.align(pre, post, join='inner')

#         if pre.sizes['x']==0 or pre.sizes['y']==0:
#             raise ValueError('Raster grids do not align, & requires reprojection')

#         # post=post.rio.reproject_match(pre)
#         # assert isinstance(post, xr.DataArray)

#         valid=(
#             (pre>0)&
#             (post>0)&
#             np.isfinite(pre)&
#             np.isfinite(post)
#         ).all(dim='band')

#         # pre=pre.where(valid)
#         # post=post.where(valid)

#         pre_db=10*np.log10(pre.where(valid))
#         post_db=10*np.log10(post.where(valid))

#         delta_db= (post_db - pre_db).astype('float32')
#         delta_db=delta_db.rio.write_nodata(np.nan)
        
#         with ProgressBar():
#             delta_db.rio.to_raster(
#                 delta_file,
#                 driver='GTiff',
#                 compress='DEFLATE',
#                 predictor=3,
#                 tiled=True,
#                 BIGTIFF='YES',
#                 lock=SerializableLock()
#             )
#         pre.close()
#         post.close()


if __name__ == '__main__':

    files_by_date={
        "20240608": [files_by_date["20240608"][1]]
    }
    
    process_acquisitions()
    #plot_coverage()

    #calculate_changes

