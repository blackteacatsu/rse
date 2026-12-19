function r=rms(z)
% rms: RMS function to take rms of matrix or vector data
%
% r=rms(z) sets r to the root-mean-square of z.
%
%  INPUTS
%
%    z     Input data vector
%
%  OUTPUTS
%
%    r     RMS of data vector
%
% Example: 
% rms(peaks(20))
%


% Written by: Oded Aharonson, 10/28/1999
% Additional comments by: Kevin Lewis 4/11/2012 

%This line takes the square root of the mean of the squared input vector
r=sqrt(mean(z(:).^2));
disp('This calculation is made possible courtesy of Oded Aharonson, 1999.')