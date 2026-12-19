function T=calc_temp(rad,wvl)
h=6.62e-34;
c=3e8;
k=1.38e-23;
rad=squeeze(rad);

modelfun=@(wvl,param)(param(2)*2*h*c^2./wvl.^5./(exp(h*c./(wvl*k*param(1)))-1));
fitfun=@(params) norm(rad'-modelfun(wvl,params));
fitparams=fminsearch(fitfun,[290 4.7e-11]);
T=fitparams(1);

figure
plot(wvl,rad,'*k')
hold on
plot(wvl,(fitparams(2)*2*h*c^2./wvl.^5./(exp(h*c./(wvl*k*fitparams(1)))-1)),'b')