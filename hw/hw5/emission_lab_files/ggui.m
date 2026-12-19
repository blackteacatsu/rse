function ggui(key)
% ggui:

gguid=get(gcf,'userdata');

if isempty(gguid),
  if exist('key','var'), disp('ignoring key'); end
  key='i';
else
  if ~exist('key','var'), key=get(gcf,'currentkey'); end;
end

switch key,
 
 case 'i'
  disp('initializing...')
  gguid.init=1;
  scrsz = get(0,'ScreenSize');
  set(gcf,'keypressfcn','ggui')
  
 case 'rightarrow',
  set (gca,'xlim',get(gca,'xlim')+.1*diff(get(gca,'xlim')));

 case 'leftarrow',
  set (gca,'xlim',get(gca,'xlim')-.1*diff(get(gca,'xlim')));

 case 'uparrow',
  set (gca,'ylim',get(gca,'ylim')-.1*diff(get(gca,'ylim')));

 case 'downarrow',
  set (gca,'ylim',get(gca,'ylim')+.1*diff(get(gca,'ylim')));

 case 'v',
  disp('resetting color scale...');
  z=get(findobj(gca,'type','image'),'cdata');
  xd=get(findobj(gca,'type','image'),'xdata');
  yd=get(findobj(gca,'type','image'),'ydata');
  if length(xd)==2
  xl=xlim; xl=[max([xl(1),1]),min([xl(2),size(z,2)])];
  yl=ylim; yl=[max([yl(1),1]),min([yl(2),size(z,1)])];
  xl=round(xl); yl=round(yl);
  %mm=minmax(z(yl(1):yl(2),xl(1):xl(2)));
  mm=prctile(vec(z(yl(1):yl(2),xl(1):xl(2))),[1 99]);
  set(gca,'clim',mm);
  else
  xl=xlim; %xl=[max([xl(1),1]),min([xl(2),size(z,2)])];
  yl=ylim; %yl=[max([yl(1),1]),min([yl(2),size(z,1)])];
  xind=find((xd)>xl(1) & (xd<xl(2)));
  yind=find((yd)>yl(1) & (yd<yl(2)));
  xl=round(xl); yl=round(yl);
  %mm=minmax(z(min(yind):max(yind),min(xind):max(xind)));
  mm=prctile(vec(z(min(yind):max(yind),min(xind):max(xind))),[1 99]);
  set(gca,'clim',mm);
  end
  
    case 'c',
        disp('resetting color scale...');
  z=get(findobj(gca,'type','image'),'cdata');
  xl=xlim; xl=[max([xl(1),1]),min([xl(2),size(z,2)])];
  yl=ylim; yl=[max([yl(1),1]),min([yl(2),size(z,1)])];
  xl=round(xl); yl=round(yl);
  mm=minmax(z);
  set(gca,'clim',mm);
        
    case 'd',
        commandwindow;

    case 'z',
        zoom;

    case 'p',
        proftool2;
 
    case 'g'
        colormap gray;
        
    case 'i',
        axis ij;
        
    case 'j'
        colormap jet;
        
    case 'e'
        axis equal;
  
    case 'o'
        temp=get(gcf,'pos');
        set(gca,'position',[25/temp(3) 25/temp(4) 1-30/temp(3) 1-30/temp(4)]);
        
    case 'l',
        set(gca,'position',[0.13 0.11 0.775 0.815])
        
    case 'y'
        ydirec=get(gca,'ydir');
        if strcmp(ydirec,'normal')
            set(gca,'ydir','reverse');
        else
            set(gca,'ydir','normal');
        end
        
     % xl=get(gca,'xlim');
 % ch=get(gcf,'chil'); 
 % for i=1:length(ch),
 %   set(ch,'xlim',xl);
 % end
  
    
  
 case 'h',
  disp(' ');
  disp('h: for this help');
  disp('d: go to desktop');
  disp('e: set axis equal');
  disp('g: set colormap gray');
  disp('i: axis ij');
  disp('j: set colormap jet');
  disp('l: "close" axes to default extent');
  disp('o: "open" axes to full figure');
  disp('v: restretch colormap');
  disp('y: toggle y-axis direction');
  disp('z: zoom toggle');
  disp(' ');
 otherwise
%  disp(['unknown key: ',key])
end
set(gcf,'WindowScrollWheelFcn',@scrollzoom)
set(gcf,'userdata',gguid);
