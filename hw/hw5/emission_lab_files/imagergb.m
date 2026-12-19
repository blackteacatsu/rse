function imagergb(imcube,r,g,b)
temp=imcube(:,:,[r g b]);
rgb=imcube(:,:,[r g b])-min(temp(:));
rgb=rgb./max(rgb(:));
axes('pos',[.1 .1 .8 .8])
imagesc(rgb)
axis normal equal xy
title(['THEMIS Band combination ' num2str(r+2) ',' num2str(g+2) ',' num2str(b+2)],'fontsize',14)