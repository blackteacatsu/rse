function [y,z]=uniqueunsort(x)
% uniqueunsort: 

y=[]; j=0;
for i=1:length(x),
  f=find(strcmp(x{i},y));
  if length(f)>0,
    z(i)=f;
  else
    j=j+1;
    z(i)=j;
    y{j}=x{i};
  end
end

