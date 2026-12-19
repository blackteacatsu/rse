function varargout = specview2(varargin)
% SPECVIEW2 M-file for specview2.fig
%      SPECVIEW2, by itself, creates a new SPECVIEW2 or raises the existing
%      singleton*.
%
%      H = SPECVIEW2 returns the handle to a new SPECVIEW2 or the handle to
%      the existing singleton*.
%
%      SPECVIEW2('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in SPECVIEW2.M with the given input arguments.
%
%      SPECVIEW2('Property','Value',...) creates a new SPECVIEW2 or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before specview2_OpeningFunction gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to specview2_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Copyright 2002-2003 The MathWorks, Inc.

% Edit the above text to modify the response to help specview2

% Last Modified by GUIDE v2.5 06-May-2005 22:52:56

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @specview2_OpeningFcn, ...
                   'gui_OutputFcn',  @specview2_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT

% --- Executes just before specview2 is made visible.
function specview2_OpeningFcn(hObject, eventdata, handles, spec, lib, atm, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to specview2 (see VARARGIN)

% Choose default command line output for specview2
handles.output = hObject;
handles.spec=spec;
handles.lib=lib;
handles.atm=atm;
% Update handles structure
guidata(hObject, handles);

a=get(hObject,'children');
a=flipud(findobj(a,'style','checkbox'));

for i=1:14
set(a(i),'string',handles.spec.groupnames(i));
end

% This sets up the initial plot - only do when we are invisible
% so window can get raised using specview2.

if strcmp(get(hObject,'Visible'),'off')
    checkbox(a(1),handles)
end

% UIWAIT makes specview2 wait for user response (see UIRESUME)
% uiwait(handles.figure1);


% --- Outputs from this function are returned to the command line.
function varargout = specview2_OutputFcn(hObject, eventdata, handles)
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;

% --- Executes on button press in pushbutton1.
function pushbutton1_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
%axes(handles.axes1);
%cla;

%popup_sel_index = get(handles.popupmenu1, 'Value');
%switch popup_sel_index
%    case 1
%        plot(rand(5));
%    case 2
%        plot(sin(1:0.01:25.99));
%    case 3
%        bar(1:.5:10);
%    case 4
%        plot(membrane);
%    case 5
%        surf(peaks);
%end


% --------------------------------------------------------------------
function FileMenu_Callback(hObject, eventdata, handles)
% hObject    handle to FileMenu (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --------------------------------------------------------------------
function OpenMenuItem_Callback(hObject, eventdata, handles)
% hObject    handle to OpenMenuItem (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
file = uigetfile('*.fig');
if ~isequal(file, 0)
    open(file);
end

% --------------------------------------------------------------------
function PrintMenuItem_Callback(hObject, eventdata, handles)
% hObject    handle to PrintMenuItem (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
printdlg(handles.figure1)

% --------------------------------------------------------------------
function CloseMenuItem_Callback(hObject, eventdata, handles)
% hObject    handle to CloseMenuItem (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
selection = questdlg(['Close ' get(handles.figure1,'Name') '?'],...
                     ['Close ' get(handles.figure1,'Name') '...'],...
                     'Yes','No','Yes');
if strcmp(selection,'No')
    return;
end

delete(handles.figure1)


% --- Executes on selection change in popupmenu1.
function popupmenu1_Callback(hObject, eventdata, handles)
% hObject    handle to popupmenu1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
axes(handles.axes1);
%cla;
%popup_sel_index = get(handles.popupmenu1, 'Value');
%switch popup_sel_index
%    case 1
%        plot(rand(5));
%    case 2
%        plot(sin(1:0.01:25.99));
%    case 3
%        bar(1:.5:10);
%    case 4
%        plot(membrane);
%    case 5
%        surf(peaks);
%end


% Hints: contents = get(hObject,'String') returns popupmenu1 contents as cell array
%        contents{get(hObject,'Value')} returns selected item from popupmenu1


% --- Executes during object creation, after setting all properties.
function popupmenu1_CreateFcn(hObject, eventdata, handles)
% hObject    handle to popupmenu1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: popupmenu controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc
    set(hObject,'BackgroundColor','white');
else
    set(hObject,'BackgroundColor',get(0,'defaultUicontrolBackgroundColor'));
end

set(hObject, 'String', {'plot(rand(5))', 'plot(sin(1:0.01:25))', 'bar(1:.5:10)', 'plot(membrane)', 'surf(peaks)'});



% --- Executes on button press in checkbox1.
function checkbox1_Callback(hObject, eventdata, handles)
% hObject    handle to checkbox1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of checkbox1
checkbox(hObject,handles)

% --- Executes on button press in checkbox2.
function checkbox2_Callback(hObject, eventdata, handles)
% hObject    handle to checkbox2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of checkbox2
checkbox(hObject,handles)

% --- Executes on button press in checkbox3.
function checkbox3_Callback(hObject, eventdata, handles)
% hObject    handle to checkbox3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of checkbox3
checkbox(hObject,handles)

% --- Executes on button press in checkbox5.
function checkbox4_Callback(hObject, eventdata, handles)
% hObject    handle to checkbox5 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of checkbox5
checkbox(hObject,handles)

% --- Executes on button press in checkbox6.
function checkbox5_Callback(hObject, eventdata, handles)
% hObject    handle to checkbox6 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of checkbox6
checkbox(hObject,handles)

% --- Executes on button press in checkbox6.
function checkbox6_Callback(hObject, eventdata, handles)
% hObject    handle to checkbox6 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of checkbox6
checkbox(hObject,handles)

% --- Executes on button press in checkbox8.
function checkbox7_Callback(hObject, eventdata, handles)
% hObject    handle to checkbox8 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of checkbox8
checkbox(hObject,handles)

% --- Executes on button press in checkbox8.
function checkbox8_Callback(hObject, eventdata, handles)
% hObject    handle to checkbox8 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of checkbox8
checkbox(hObject,handles)

% --- Executes on button press in checkbox10.
function checkbox9_Callback(hObject, eventdata, handles)
% hObject    handle to checkbox10 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of checkbox10
checkbox(hObject,handles)

% --- Executes on button press in checkbox10.
function checkbox10_Callback(hObject, eventdata, handles)
% hObject    handle to checkbox10 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of checkbox10
checkbox(hObject,handles)

% --- Executes on button press in checkbox12.
function checkbox11_Callback(hObject, eventdata, handles)
% hObject    handle to checkbox12 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of checkbox12
checkbox(hObject,handles)

% --- Executes on button press in checkbox12.
function checkbox12_Callback(hObject, eventdata, handles)
% hObject    handle to checkbox12 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of checkbox12
checkbox(hObject,handles)

% --- Executes on button press in checkbox14.
function checkbox13_Callback(hObject, eventdata, handles)
checkbox(hObject,handles)
% hObject    handle to checkbox14 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of checkbox14
%num=13;
%flag=get(hObject,'Value');
%data=[1:10];
%a=(get(hObject,'parent'));
%a=(get(a,'children'));

%for i=15:-1:2
%    ind(16-i)=get(a(i),'Value');
%end
%checkboxon=find(ind==1);
%group_spectra_nums=[];
%for i=1:length(checkboxon)
    %if exist('group_spectra_nums')
%        group_spectra_nums=cat(1,group_spectra_nums,strmatch(handles.spec.groupnames(checkboxon(i)),handles.lib.group));
    %else
    %    group_spectra_nums=strmatch(handles.spec.groupnames(checkboxon(i)),handles.lib.group);
    %end
%end
%cosurf=handles.spec.coeff(group_spectra_nums,1);
%surfspectra=handles.lib.data(group_spectra_nums,:,:);
%surfspectra=reshape(surfspectra,size(surfspectra,1),size(surfspectra,3));
%sumsurf=sum(repmat(cosurf,1,73).*surfspectra,1);
%coatm=handles.spec.coeff(33:38,1);
%sumatm=sum(repmat(coatm,1,73).*squeeze(handles.atm.data));
%if(ind(14)==1)
%    sumsurf=sumsurf+handles.spec.coeff(end,1);
%end
%grp{16-num}=strmatch(handles.spec.groupnames(16-num),handles.lib.group);
%if(ind(13)==0)
%    hold off
%    plotwb2(handles.spec.xaxis(:,1),squeeze(handles.spec.measured(1,:,:)),'k--')
%    hold on
%    plotwb2(handles.spec.xaxis(:,1),squeeze(handles.spec.rematm(:,1)),'k')
    %plotwb2(handles.spec.xaxis(:,1),squeeze(handles.spec.measured(1,:,:))-sumatm'+sum(coatm),'r')
%    plotwb2(handles.spec.xaxis(:,1),1+sumsurf'-sum(cosurf))
%    plotwb2(handles.spec.xaxis(:,1),squeeze(handles.spec.modeled(:,1)),'r')
    %   ylim([.8 1.05]); xlim([0 1500])
%else
%    hold off
%    plotwb2(handles.spec.xaxis(:,1),squeeze(handles.spec.measured(1,:,:)),'k--')
%   hold on
%    plotwb2(handles.spec.xaxis(:,1),squeeze(handles.spec.rematm(:,1)),'k')
%    plotwb2(handles.spec.xaxis(:,1),squeeze(handles.spec.modeled(:,1)),'r')
%    plotwb2(handles.spec.xaxis(:,1),1+sumsurf'-sum(cosurf)+sumatm'-sum(coatm))
%end
% --- Executes on button press in checkbox14.
function checkbox14_Callback(hObject, eventdata, handles)
% hObject    handle to checkbox14 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% Hint: get(hObject,'Value') returns toggle state of checkbox14
%checkbox(hObject,handles)




% --- If Enable == 'on', executes on mouse press in 5 pixel border.
% --- Otherwise, executes on mouse press in 5 pixel border or over pushbutton1.
function pushbutton1_ButtonDownFcn(hObject, eventdata, handles)
% hObject    handle to pushbutton1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on slider movement.
function slider1_Callback(hObject, eventdata, handles)
% hObject    handle to slider1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'Value') returns position of slider
%        get(hObject,'Min') and get(hObject,'Max') to determine range of slider


% --- Executes during object creation, after setting all properties.
function slider1_CreateFcn(hObject, eventdata, handles)
% hObject    handle to slider1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: slider controls usually have a light gray background.
if isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor',[.9 .9 .9]);
end


% --- Executes on key press over pushbutton1 with no controls selected.
function pushbutton1_KeyPressFcn(hObject, eventdata, handles)
% hObject    handle to pushbutton1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on key press over popupmenu1 with no controls selected.
function popupmenu1_KeyPressFcn(hObject, eventdata, handles)
% hObject    handle to popupmenu1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- If Enable == 'on', executes on mouse press in 5 pixel border.
% --- Otherwise, executes on mouse press in 5 pixel border or over popupmenu1.
function popupmenu1_ButtonDownFcn(hObject, eventdata, handles)
% hObject    handle to popupmenu1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

function checkbox(hObject,handles)
a=(get(hObject,'parent'));
a=get(a,'children');
a=flipud(findobj(a,'style','checkbox'));


ind=cell2mat(get(a,'value'));
checkboxon=find(ind==1);

group_spectra_nums=[];
for i=1:length(checkboxon)
    group_spectra_nums=cat(1,group_spectra_nums,strmatch(handles.spec.groupnames(checkboxon(i)),handles.lib.group));
end

cosurf=handles.spec.coeff(group_spectra_nums,1);
coatm=handles.spec.coeff(33:38,1);

surfspectra=handles.lib.data(group_spectra_nums,:,:);
surfspectra=reshape(surfspectra,size(surfspectra,1),size(surfspectra,3));

sumsurf=sum(repmat(cosurf,1,73).*surfspectra,1);
sumatm=sum(repmat(coatm,1,73).*squeeze(handles.atm.data));

hold off
plotwb2(handles.spec.xaxis,squeeze(handles.spec.measured(:,1)),'k--')
hold on
plotwb2(handles.spec.xaxis,squeeze(handles.spec.rematm(:,1)),'k')

if(ind(13)==0)
    plotwb2(handles.spec.xaxis,squeeze(handles.spec.modsur(:,1)),'r')
    plotwb2(handles.spec.xaxis,sum(handles.spec.coeff(:,1))+sumsurf'-sum(cosurf))
    rms=sqrt(mean((handles.spec.rematm(:,1)-(sum(handles.spec.coeff(:,1))+sumsurf'-sum(cosurf))).^2));
else
    plotwb2(handles.spec.xaxis,squeeze(handles.spec.modeled(:,1)),'r')
    plotwb2(handles.spec.xaxis,sum(handles.spec.coeff(:,1))+sumsurf'-sum(cosurf)+sumatm'-sum(coatm))
    rms=sqrt(mean((squeeze(handles.spec.measured(:,1))-(sum(handles.spec.coeff(:,1))+sumsurf'-sum(cosurf)+sumatm'-sum(coatm))).^2));
end

set(handles.text1,'String',[' rms error = ' num2str(rms,'%0.4f') ''],'fontsize',28)
set(handles.axes1,'fontsize',16)
xlabel('Wavenumber (cm^-^1)')
ylabel('Emissivity')
legend('Measured Spectrum','Atmosphere Removed','Best Fit Model','Your model','location','southeast')





