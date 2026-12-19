function varargout=verbose(str,level)
% verbose: function to display message str if verbose is turned on.
%
% By default verbose is on. To turn off use
% verbose off;
% verbose with no arguments returns the current verbose state.
% Advance usage allows verbose levels: off is 0, on is 1, debug is 2,
% and higer debug modes follow.
%
% Examples:
% verbose on;         % turns verbose on  (level=1)
% verbose off;        % turns verbose off (level=0)
% verbose(str);       % simple usage.
% verbose(str,0);     % print a "level 0" message.
% verbose('debug')    % set verbose level to 2.
% verbose(['x: ',num2str(x)],'debug')   % Print a debug message.
% verbose             % return current verbose level.
%
% Oded Aharonson; 5/3/00

persistent verbose_flag ;
%mlock;

if (length(verbose_flag) == 0)
  verbose_flag=1;
end

if (exist('level') & ischar(level))
  if strcmp(level,'off')
    level=0;
  elseif strcmp(level,'on')
    level=1;
  elseif strcmp(level,'debug')
    level=2;
  else
    error('verbose: illegal label!')
  end
end
  
if ~exist('str'),
  varargout{1}=verbose_flag;
else
  if ~ischar(str),
    verbose_flag=str;
  elseif strcmp(str,'off'),
    if ~exist('level'),
      verbose_flag=0;
    else
      if level<=verbose_flag,
	disp(str);
      end
    end
  elseif strcmp(str,'on'),
    if ~exist('level'),
      verbose_flag=1;
    else
      if level<=verbose_flag,
	disp(str);
      end
    end
  elseif strcmp(str,'debug'),
    if ~exist('level'),
      verbose_flag=2;
    else
      if level<=verbose_flag,
	disp(str);
      end
    end
  else
    if ~exist('level'), level=1; end
    if level<=verbose_flag,
      disp(str);
    end
  end
end
