function X = decon(obsspec,libstruct,wavelohi,exclude,atmstruct,bbflag)
% decon - deconvolve spectra with non-neg constraints and grouping
%
% Usage:
%  X = decon(obsspec,libstruct[,wavelohi][,exclude][,basename][,atmstruct][,bbflag])
%
%does not work on spectra arranged in x AND y direction (ie, cubes)
%
%Argument setup examples:
% obsspec=load('mixed_spectra_filename.txt'); or
% obsspec=hdfreaddv('myspectra.hdf');     
% libstruct=hdfreaddv('lib.hdf');
% wavelohi=[250,1301];
% exclude=[vec1;vec2;vec3;vec4]; %e.g., [5;9;1;32], use [] if nothing is to be excluded
% basenum='crater1'; % will write several files beginning with 'crater1_'  Set to 0 if you
%                    % don't want to write files
% atm=hdfreaddv('myatmlib.hdf');
%
%Examples:
%[foo,groups]=decon(spec,lib2,[250,1305],[16;10],'junk',atm)
%         foo=decon(spec2.data(14,:,:),lib2,[250,1305],[16;10],0,atm)
%         foo=decon(spec2.data,lib2,[250,1305],[0],0)      
%  
%plotwb2(foo.xaxis,foo.rematm,foo.xaxis,foo.modsur)
%
%Currently, groups are formed by scanning .group, and forming a new group index every 
%time it encounters a unique group label.  So, "sheet-silicate" and "sheet silicate" would 
%be different groups.  If you want to combine groups, like "clays" and "glass", you have 
%to change both labels so that they match (such as "clays + glass") and re-run decon.
%
%D. Rogers & O. Aharonson 8/2006
%

if isstruct(libstruct),
  libspec=libstruct.data;
  libwn=libstruct.xaxis;
  libnames=libstruct.label;
else
  libspec=libstruct;
  libwn=1:size(libspec,2);
  for i=1:size(libspec,1), libnames{i}=num2str(i); end;
end

if ndims(libspec)==3,
  libspec=transpose(squeeze(libspec));
end
if ndims(obsspec)==3,
  obsspec=transpose(squeeze(obsspec));
end
if ndims(libwn)==3,
  libwn=transpose(squeeze(libwn));
end

defaultval('atmstruct',[]);
if length(atmstruct)>0,
  if isstruct(atmstruct),
    atmspec=atmstruct.data;
  else
    atmspec=atmstruct;
  end
  if ndims(atmspec)==3,
    atmspec=transpose(squeeze(atmspec));
  end
  libspec=cat(2,libspec,atmspec);
  natm=size(atmspec,2);
  libnames=cat(1,libnames,atmstruct.label);
else
  natm=0;
end;

emgroup={};
if isfield(libstruct,'group'),
  emgroup=cat(1,emgroup,libstruct.group);
end
if natm>0,
  emgroup=cat(1,emgroup,atmstruct.group);
end

defaultval('bbflag',1);
if bbflag,
  %add blackbody
  emgroup{end+1}='Black Body';
  libspec(:,end+1)=1;
  libnames{end+1}='Black Body';
end

nch=size(libspec,1); 
nem=size(libspec,2);

defaultval('exclude',[]);
nspecs=size(obsspec,2);

if size(obsspec,1)~=nch,
  error(['decon: library and observed spectrum must have the same number of channels!']);
end

nsurf=nem-natm-bbflag; % number of surface endmembers

%set up group indices
%[groupnames,junk,groupindex]=unique(emgroup);
[groupnames,groupindex]=uniqueunsort(emgroup);

% set wavelength range for modeling
f=find((libwn<=wavelohi(2))&(libwn>=wavelohi(1)));
libspeccut=libspec(f,:);    %only operate on channels selected above
obsspeccut=obsspec(f,:);    %only operate on channels selected above

for h=1:nspecs,
  cons=-eye(nem); 
  cons((nsurf+1):(end),(nsurf+1):(end))=0; % do not constrain black body component (or atmospheric components) to be non-negative
  zer=zeros(nem,1);
  thebeq=zeros(nem,1);   %can force coefficients of certain endmembers if desired
                         %for example: thebeq(49,1)=.35; 
  theAeq=zeros(nem,nem); %set endmember numbers in theAeq to equal 1 if you want to exclude them from fitting
  for i=1:length(exclude),
    theAeq(exclude(i),exclude(i))=1; 
  end;

  opts=optimset('display','off');
  [coeff,junk,junk,ef,output]=lsqlin(libspeccut,obsspeccut(:,h),...
                                     cons,zer,theAeq,thebeq,[],[],[],opts);  %constrained lsq 
  modspec=libspec*coeff;       %create reconstructed spectrum
  measmoddiff=obsspec(:,h)-modspec; %create measured-modeled difference spectrum
 
  if natm > 0
    if bbflag,
      surfcoeff=cat(1,coeff(1:(end-natm-1)),coeff(end));   %cat surface and bb coeffs, exclude atm coeffs   
      surfend=cat(2,libspec(:,1:(end-natm-1)),libspec(:,end));    
    else
      surfcoeff=coeff(1:(end-natm));
      surfend=libspec(:,1:(end-natm));
    end
    atmcoeff=sum(coeff((nsurf+1):(nsurf+natm)));        
    modsur=(surfend*surfcoeff)+atmcoeff;                 %create modsur spectrum
    rematm=modsur+measmoddiff;                           %create rematm spectrum 
  end;
  
  coeffsmallvals=find(coeff(1:(end-natm-bbflag))<1e-7*max(coeff));  % set small values to zero for lscov
  coeff(coeffsmallvals)=0;
  
  %calculate variance-covariance and stddev of non-zero coefficients

  %unnormalized for blackbody
  nz=find(coeff~=0);
  [coeffnz,stdcoeffnz,covmse,covs]=lscov(libspeccut(:,nz),obsspeccut(:,h));
  coeff2=zeros(size(coeff));
  coeff2(nz)=coeffnz;
  stdcoeff2=zeros(size(coeff));
  stdcoeff2(nz)=stdcoeffnz;
  
  groupindexnz=groupindex(nz);
  
  %choose the minimim value for which covariance is reported 
  
  %colcovs=find(covs);      %|either take the stddev of the whole covariance matrix
  %colcovs2=covs(colcovs);  %|
  %covstddev=std(colcovs2); %| -or- 
  
  ltri=tril(covs,0);        %|
  colcovs=find(ltri);       %|take the stddev of the lower triangular half of the
  colcovs2=ltri(colcovs);   %|covariance matrix, including the diagonal
  covstddev=std(colcovs2) ; %| -or- 
  
  %ltri=tril(covs,-1);      %|
  %colcovs=find(ltri);      %|take the stddev of the lower triangular half of the
  %colcovs2=ltri(colcovs);  %|covariance matrix, NOT including the diagonal
  %covstddev=std(colcovs2) ;%| -or- 
  
  %covstddev=               %|user can input value here
  
  %build array of covarying endmember indices        
  for i=1:length(nz),
    cov_endmem_labels{i}=find(abs(covs(i,:))>covstddev);
  end;
  

  %unconstrained lsq with iterative ejection of endmembers with negative coefficients
  posnames=libnames(1:nsurf); yy=libspeccut; nnames=libnames;
  yy(:,exclude)=0;
  ypos=yy(:,1:nsurf);
  nzi=1:nem;
  nzipos=1:nsurf;
  %minc=-0.02;
  minc=0;
  while 1,
    ctmp=lscov(yy,obsspeccut(:,h));
    % do not constrain atm or black body component to be non-negative
    f=find(ctmp(1:(end-natm-bbflag))>=minc); 
    if length(f)==(length(ctmp)-natm-bbflag), break; end;
    nzipos=nzipos(f);
    ypos=ypos(:,f);                                  
    yy=cat(2,ypos,yy(:,(end-natm-bbflag+1):(end)));  
    nzi=cat(2,nzipos,nzi((end-natm-bbflag+1):(end)));    
    if length(f)==(length(ctmp)-natm-bbflag), break; end;
    disp(['decon: kept ',num2str(length(f)),' end members']);
  end
  coeffi=zeros(nem,1); coeffi(nzi)=ctmp;% coeffi_fg=coeffi(nzi);        
  rmsi=rms(libspeccut*coeffi-obsspeccut(:,h));   %calculate rms error

  groupindexnzi=groupindex(nzi);
         
  modspeci=libspec*coeffi;       %create reconstructed spectrum, iterative
  measmoddiffi=obsspec(:,h)-modspeci;  %create measured-modeled difference spectrum, iterative
         
  if natm > 0
    if bbflag,
      surfcoeffi=cat(1,coeffi(1:(end-natm-1)),coeffi(end));           %cat surface and bb coeffis, exclude atm coeffis   
      surfendi=cat(2,libspec(:,1:(end-natm-1)),libspec(:,end));    
    else
      surfcoeffi=coeffi(1:(end-natm));
      surfendi=libspec(:,1:(end-natm));
    end
    atmcoeffi=sum(coeffi((nsurf+1):(nsurf+natm)));        
    modsuri=(surfendi*surfcoeffi)+atmcoeffi;                 %create modsuri spectrum
    rematmi=modsuri+measmoddiffi;                              %create rematmi spectrum 
                                                               %rematm2i=rematm(f);
                                                               %modsur2i=modsur(f);
  end
  
  %calculate error propagation for groups defined above

  ngroups=length(groupnames);

  for i=1:ngroups,
    gf=find(groupindex==i);
    gfnz=find(groupindexnz==i);
    groupcoeff(i)=sum(coeff(gf));%changed from coeff2 9/18/20 KWL
    groupcoeffi(i)=sum(coeffi(gf));
    groupstd(i)=sqrt(sum(sum(covs(gfnz,gfnz))));
  end

%calculate rms error
rmsf=rms(libspeccut*coeff-obsspeccut(:,h));

%print results to screen
disp(' ');
fprintf(1,'Mixed spectrum number %2.3i  \n',h) 
disp('iterative    lsqlin(nnls)              Library label     vector#  excluded (1=yes,0=no)');

fprintf(1,'%7.2f    %7.2f    %33s\n',...
        100*rmsi,100.*rmsf,'RMS*100');
if bbflag,
  fprintf(1,'%7.2f    %7.2f    %33s\n',...
          100.*coeffi(nem),100.*coeff(nem),libnames{nem});
end

for i=1:(nem-natm-bbflag),
  fprintf(1,'%7.2f    %7.2f    %33s     %2.3i   %3.1i\n',...
          100.*coeffi(i),100.*coeff(i),libnames{i},i, theAeq(i,i));
% print normalized coefficients:
%  fprintf(1,'%7.2f    %7.2f    %33s     %2.3i   %3.1i\n',...
%         100.*coeffi(i)./sum(coeffi(1:(end-natm-1))),100.*coeff(i)./sum(coeff(1:(end-natm-1))),libnames{i},i, theAeq(i,i));
end

if natm > 0
  for i=(nsurf+1):(nsurf+natm),   %print atmospheric concentrations
    fprintf(1,'%7.2f    %7.2f    %33s     %2.3i   %3.1i\n',...
            100.*coeffi(i), 100.*coeff(i), libnames{i}, i, theAeq(i,i));
    %  end  
  end
end

%create covarying labels
for i=1:length(nz),
  junknames{i}=num2str(cov_endmem_labels{i},'%d ');
end;

%print positive endmember concentrations, abundances, stddevs and labels    
%names=cat(1,names(1:(end-natm-1)),names(end)); 

fprintf(1, '\n');
fprintf(1,'The standard deviation of the lower triangular half of the covariance matrix is %f \n', covstddev);
fprintf(1,'                                      \n');
fprintf(1,['Unnormalized for bb    Normalized for bb     Pos. End-  Group Endmem label                    Endmems w/ |covariance| > %f \n'], covstddev);
fprintf(1,['coefficients  stddev   coefficients  stddev   member #   #\n']);
for i=1:length(nz),
  fprintf(1, '%7.2f     %7.2f    %7.2f      %7.2f     %3.0i    %3.0i     %-34s    %-20s        \n',...
          coeffnz(i)*100, stdcoeffnz(i)*100, coeffnz(i)/sum(coeffnz(1:(end-natm-bbflag)))*100, ...
	stdcoeffnz(i)/sum(coeffnz(1:(end-natm-bbflag)))*100, i, groupindex(nz(i)),...
	 libnames{nz(i)}, junknames{i});  
end

%print grouped abundances, stddev, and labels
fprintf(1, '\n');
fprintf(1, 'Abundances and stddev for user-defined groups:\n');
fprintf(1, '\n');
fprintf(1, 'Iterative        |     Lsqlin             Lsqlin   \n');

fprintf(1,'BB-normalized,   |  BB-normalized,    Group variances    Group#      Group labels \n');
fprintf(1,'group abundances |  group abundances     \n');


ngroupssurf=ngroups-bbflag-(natm>0);

for i=1:ngroupssurf,
  fprintf(1, '%10.2f      %10.2f      %12.3f       %8.0i       %s \n',....
          (groupcoeffi(i)/sum(groupcoeffi(1:ngroupssurf)))*100, (groupcoeff(i)/sum(groupcoeff(1:ngroupssurf)))*100, ...
	(groupstd(i)/sum(groupcoeff(1:ngroupssurf)))*100, i, groupnames{i});
end

if natm>0,
  i=ngroups-bbflag;
  fprintf(1, '%10.2f      %10.2f      %12.3f       %8.0i       %s \n',....
          (groupcoeffi(i))*100, (groupcoeff(i))*100, (groupstd(i))*100, i, groupnames{i}); 
end

%  fprintf(1, '%10.2f      %10.2f      %12.3f       %8.0i       %s \n',....
%       (groupcoeffi(end))*100, (groupcoeff(end))*100, (groupstd(end))*100, ngroups, groupnames{end});

X.groupcoeff(:,h)=groupcoeff;
X.groupstd(:,h)=groupstd;
X.groupcoeffi(:,h)=groupcoeffi;
X.groupnames(:,h)=groupnames;
X.coeff(:,h)=coeff;%note, changed from coeff2 to coeff 9/18/20 KWL
X.coeffi(:,h)=coeffi;
X.stdcoeff(:,h)=stdcoeff2;
X.rmsf(h)=rmsf;
X.rmsi(h)=rmsi;
X.modeled(:,h)=libspec*coeff;%note, changed from coeff2 to coeff 9/18/20 KWL
X.modeledi(:,h)=libspec*coeffi;
X.exclude(:,h)=diag(theAeq);
X.rematm(:,h)=rematm;
X.rematmi(:,h)=rematmi;
X.modsur(:,h)=modsur;
X.modsuri(:,h)=modsuri;
end
X.measured=obsspec;
X.wavelohi=wavelohi;
X.xaxis=libwn;
