function varargout=plotwb2(varargin)
% plotwb: plot with breaks
%
% Example:
%  
%  x=[1:10,40:50]; y=sqrt(x);
%  plotwb(x,y);
%
h=plot(varargin{:});
if nargout==1,
  varargout{1}=h;
end

for i=1:length(h),
  x=get(h(i),'xdata'); y=get(h(i),'ydata');
  [x,y]=addnans(x,y);
  set(h(i),'xdata',x,'ydata',y);
end

function [x,y]=addnans(x,y)
dx=diff(x);
md=median(dx);
f=find(dx>md*5);
for i=1:length(f)
  x=[x(1:f(i)),nan,x((f(i)+1):end)];
  y=[y(1:f(i)),nan,y((f(i)+1):end)];
end
set(gca,'xdir','rev')
