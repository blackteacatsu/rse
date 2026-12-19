function bandview(imcube,wvl)
key='';
figure
band=1;
imagesc(squeeze(imcube(:,:,band)))
axis equal xy tight
colormap gray
colorbar
caxis([min(imcube(:)) max(imcube(:))])
while ~strcmp(key,'q')
    title(['Band ' num2str(band) ' (' num2str(wvl(band)*1e6) ' microns), left/right to switch, q to quit' newline])
    pause
    key=get(gcf,'currentkey');
    if strcmp(key,'leftarrow') && band>1
        band=band-1;
        imagesc(squeeze(imcube(:,:,band)))
        axis equal xy tight
        colorbar
        caxis([min(imcube(:)) max(imcube(:))])
    elseif strcmp(key,'rightarrow') && band<size(imcube,3)
        band=band+1;
        imagesc(squeeze(imcube(:,:,band)))
        axis equal xy tight
        colorbar
        caxis([min(imcube(:)) max(imcube(:))])
    end
   
end