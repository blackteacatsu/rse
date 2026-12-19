function [path,name,ext]=star69()
% star69: who called me? returns calling function name if exists.

str=dbstack;
if length(str) > 2
  str=str(3).name;
else
  str='';
end
[path,name,ext]=fileparts(str);
if nargout==1,
  path=name;
end
