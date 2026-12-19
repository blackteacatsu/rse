function defaultval(arg,defval,quiet)
% defaultval: sets a variable to a default value if the variable is undefined.
%
% Checks if a variable arg exists in the caller's workspace,
% if nonexistent or if empty arg is set to value defval in caller's workspace
% If quiet does not exist or is 1, then will print value being used to screen.
%
% Example:
%
% function y=pow2(x,n)
% defaultval('n',2)
% y=x.^n;
%
%
% Written by Keli, 5/1/00
% Modified by Oded Aharonson, 5/1/00

if ~exist('quiet'),
  quiet=0;
end

flag=1;
if evalin('caller',[ 'exist(''' arg ''')']);,
  flag=evalin('caller',[ 'isempty(' arg ')']);
end
if flag,
  if ~quiet,
    if (ischar(defval) | length(defval)<3)
      [path,prog,ext]=star69;
      verbose([prog,': Using ',arg,'=',num2str(defval)]);
    end
  end
  assignin('caller',arg,defval);
end
  
