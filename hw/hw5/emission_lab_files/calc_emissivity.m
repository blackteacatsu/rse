function [emiss,Tsurf]=calc_emissivity(rad,wvl)
% calc_emissivity: emissivity normalization temperature-emissivity separation
%
%   [emiss,Tsurf]=calc_emissivity(rad,wvl)
%
%   rad  radiance, either a single spectrum (1 x n or n x 1) or an image
%        cube (rows x cols x n), in W/cm^2/sr/micron (THEMIS units)
%   wvl  wavelengths in meters (n values), e.g. wvl_radiance
%
% For each pixel, a brightness temperature is computed in every band assuming
% emissivity = 1. The maximum brightness temperature is taken as the surface
% temperature (Tsurf), and emissivity is radiance / B(Tsurf) in every band.
% Emissivity is therefore relative to the band with the highest brightness
% temperature.
%
% Example (bands 3:9 only, as in calc_temp):
%   [e,T]=calc_emissivity(radiance(:,:,3:9),wvl_radiance(3:9));

h=6.62e-34;
c=3e8;
k=1.38e-23;

wvl=wvl(:)';                      % row vector, 1 x n
sz=size(rad);
if isvector(rad)
    sz=[1 numel(rad)];
end
n=sz(end);
if n~=numel(wvl)
    error('calc_emissivity: rad has %d bands but wvl has %d values',n,numel(wvl));
end
R=reshape(rad,[],n)*1e10;         % W/cm^2/sr/micron -> W/m^2/sr/m

c1=2*h*c^2./wvl.^5;
Tb=(h*c./(wvl*k))./log(1+c1./R);  % brightness temperature, each band
Tsurf=max(Tb,[],2);               % assumed surface temperature
B=c1./(exp((h*c./(wvl*k))./Tsurf)-1);   % blackbody radiance at Tsurf
emiss=R./B;

if numel(sz)==3
    emiss=reshape(emiss,sz);
    Tsurf=reshape(Tsurf,sz(1:2));
end
