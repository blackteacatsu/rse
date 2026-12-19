function scrollzoom(~,event)
%
%Use the mouse scroll wheel to zoom in and out of a figure
%
%Designed to be invoked as a callback to the 
%WindowScrollWheelFcn property of a figure
%
%i.e. - set(gcf,'WindowScrollWheelFcn',@scrollzoom)
%
%Kevin Lewis, 2010
%


xlim(xlim+.02*diff(xlim)*[1 -1]*event.VerticalScrollCount)
ylim(ylim+.02*diff(ylim)*[1 -1]*event.VerticalScrollCount)
zlim(zlim+.02*diff(zlim)*[1 -1]*event.VerticalScrollCount)