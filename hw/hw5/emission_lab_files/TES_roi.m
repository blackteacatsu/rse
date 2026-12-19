 load lab_emissivity_THEMIS.mat emiss ROI
 
 imagergb(emiss,6,5,3)
 hold on
 plot(ROI(1).X,ROI(1).Y)
 plot(ROI(2).X,ROI(2).Y)
 legend('Unit 1','Unit 2')