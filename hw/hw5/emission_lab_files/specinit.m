lib=hdfreaddv('spectral_library_ge151.hdf');
atm=hdfreaddv('atmlib_73channels.hdf');
unit1=hdfreaddv('nili_unit1_specs.hdf');
%unit1.data=cat(3,unit1.data(:,:,9:35),unit1.data(:,:,65:110));
%u1=decon(unit1.data,lib,[200 1305],[],atm);
unit2=hdfreaddv('nili_unit2_specs.hdf');
%unit2.data=cat(3,unit2.data(:,:,9:35),unit2.data(:,:,65:110));
%u2=decon(unit2.data,lib,[200 1305],[],atm);
%specview2(u1,lib,atm)