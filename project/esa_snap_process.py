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

runtime=Runtime.getRuntime()

print(f"Maximum heap: {runtime.maxMemory() / 1024**3:.2f} GB")
print(f"Allocated heap: {runtime.totalMemory() / 1024**3:.2f} GB")
print(f"Free heap: {runtime.freeMemory() / 1024**3:.2f} GB")

data_dir=Path("./esa_sentinel_1_grd/sentinel1_downloads")
output_dir=Path("./esa_sentinel_1_grd/processed_sar")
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


def preprocess(files, products:list):
    sources=[]

    for file in files:
        print(f'Reading {file.name}', flush=True)

        product=ProductIO.readProduct(str(file.resolve()))

        if product is None:
            raise RuntimeError(f'Cannot read {file}')

        products.append(product)

        # Thermal noise remove before slice assembly
        denoised=snap_operator(
            'ThermalNoiseRemoval',
            product
        )

        products.append(denoised)
        sources.append(denoised)

        check_memory()

    source_array=jpy.array(
        'org.esa.snap.core.datamodel.Product',
        sources
    )

    print('Assembling slices...', flush=True)

    assembled=GPF.createProduct(
        'SliceAssembly',
        HashMap(),
        source_array
    )
    products.append(assembled)

    print(
        'Assembled dimensions: ',
        assembled.getSceneRasterWidth(),
        assembled.getSceneRasterHeight()
    )

    orbit = snap_operator(
        'Apply-Orbit-File',
        assembled
    )
    products.append(orbit)
    check_memory()

    # denoised = snap_operator(
    #     'ThermalNoiseRemoval',
    #     orbit
    # )
    # products.append(denoised)
    # check_memory()

    calibrated = snap_operator(
        'Calibration',
        denoised,
        outputSigmaBand=True,
        selectedPolarisations='VV,VH'
    )
    products.append(calibrated)
    check_memory()

    # subset=snap_operator(
    #     'Subset',
    #     calibrated,
    #     geoRegion=aoi_geometry,
    #     copyMetadata=True
    # )
    # products.append(subset)
    # check_memory()

    filtered = snap_operator(
        'Speckle-Filter',
        calibrated,
        filter='Lee',
        filterSizeX=5,
        filterSizeY=5
    )
    products.append(filtered)
    check_memory()

    corrected = snap_operator(
        "Terrain-Correction",
        filtered,
        demName="SRTM 1Sec HGT",
        pixelSpacingInMeter=10.0,
        mapProjection="EPSG:32720",
        alignToStandardGrid=True
    )
    products.append(corrected)

    return corrected

for date, files in files_by_date.items():
    start=time.perf_counter()
    products=[]

    output=output_dir / f'S1A_{date}_VV_VH.tif'

    if output.exists():
        print(f'Skipping completed acquisition {date}')
        continue

    print(f'\nProcessing {date}', flush=True)

    try:
        processed=preprocess(files, products)

        print('Output bands:', list(processed.getBandNames()))
        print('Writing GeoTIFF...', flush=True)

        temporary=output.with_suffix('.partial.tif')

        ProductIO.writeProduct(
            processed, 
            str(temporary.resolve()),
            "GeoTIFF-BigTIFF"
        )

        temporary.replace(output)

        elapsed=(time.perf_counter() - start) / 60

        print(f'Completed {date} in {elapsed:.2f} minutes')

    finally:
        for product in reversed(products):
            product.dispose()
        
        products.clear()
        gc.collect()

def main()-> None:
    from dask.diagnostics import ProgressBar
    from dask.utils import SerializableLock
    
    pre_file=output_dir/'S1A_20240608_VV_VH.tif'
    post_file=output_dir/'S1A_20241006_VV_VH.tif'
    delta_file=output_dir / 'S1A_2024_Jun_Oct_delta_dB_VV_VH.tif'

    chunks={'x':2048, 'y':2048}

    with(
        rxr.open_rasterio(pre_file, masked=True, chunks=chunks)as pre, 
        rxr.open_rasterio(post_file, masked=True, chunks=chunks) as post,
    ):

        # print(f'Pre-Fire CRS: {pre.rio.crs}, Post-Fire CRS: {post.rio.crs}')
        # print(f'Pre-Fire Resolution: {post.rio.resolution()}, Post-Fire Resolution: {post.rio.resolution()}')

        if pre.rio.crs != post.rio.crs:
            raise ValueError('CRS mismatch')

        if not np.allclose(pre.rio.resolution(), post.rio.resolution()):
            raise ValueError('Resolution mismatch')

        if pre.attrs.get('long_name') != post.attrs.get('long_name'):
            raise ValueError('Band order mismatch')

        pre, post=xr.align(pre, post, join='inner')

        if pre.sizes['x']==0 or pre.sizes['y']==0:
            raise ValueError('Raster grids do not align, & requires reprojection')

        # post=post.rio.reproject_match(pre)
        # assert isinstance(post, xr.DataArray)

        valid=(
            (pre>0)&
            (post>0)&
            np.isfinite(pre)&
            np.isfinite(post)
        ).all(dim='band')

        # pre=pre.where(valid)
        # post=post.where(valid)

        pre_db=10*np.log10(pre.where(valid))
        post_db=10*np.log10(post.where(valid))

        delta_db= (post_db - pre_db).astype('float32')
        delta_db=delta_db.rio.write_nodata(np.nan)
        
        with ProgressBar():
            delta_db.rio.to_raster(
                delta_file,
                driver='GTiff',
                compress='DEFLATE',
                predictor=3,
                tiled=True,
                BIGTIFF='YES',
                lock=SerializableLock()
            )
        pre.close()
        post.close()


if __name__ == '__main__':
    main()

