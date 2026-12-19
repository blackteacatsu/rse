function data=hdfreaddv(fn)
% hdfreaddv: read davinci type hdf file

in=hdf5info(fn);
in=in.GroupHierarchy.Datasets;

data=struct(strrep(in(1).Name(2:end),'.','_'),nan);
for i=1:length(in)
  x=hdf5read(in(i));
  if isstruct(x), x=x.Data; end
  if isa(x,'hdf5.h5string')
    x=textscan(x.Data,'%[^\n]\n');
    x=x{1};
  end
  %  x=squeeze(x);
  fieldn=strrep(in(i).Name(2:end),'.','_');
  if isa(x,'single'), 
%    disp(['hdfreaddv: converting to double field: ',in(i).Name(2:end)]);
    x=double(x); 
  end
  %if length(size(x))>2,
  if isa(x,'numeric'),
    % matlab reads hdf files with different index order from davinci
    if strcmp(version('-release'),'14'),
      z=zeros(circshift(size(x),[0,1]));
      z(:)=permute(x,[2,1,3]); x=z;
    else
      z=zeros(circshift(size(x),[0,1]));
      z(:)=permute(x,[2,1,3]); x=z;
      x=permute(x,[1,3,2]);
    end      
    disp(['hdfreaddv: reshaping field ',fieldn]);
  end
  fieldn=strrep(in(i).Name(2:end),'.','_');
  data=setfield(data,fieldn,x);
end




