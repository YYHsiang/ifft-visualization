Pars.fs= 200; % 200 Mhz
Pars.fc = 25; % 25 Mhz
Pars.N = 100;
Pars.add_sidelobe = false;
Pars.plot_angle = false;

%% Output image folder path
Pars.image_folder_path = './results/';
[status,msg] = mkdir(Pars.image_folder_path);

%% Signal with sidelobe interference
signalInter = zeros([1 Pars.N]);
signalInter(floor(Pars.N/2) + 1) = 1; % mainlobe
if(Pars.add_sidelobe)
    signalInter(floor(Pars.N/2) + 3) = 0.5; % sidelobe
end

%% fft
% signal_fft = fftshift(fft(signalInter));
signal_fft = fft(signalInter);
signal_ifft_matrix = [];

for k = 0:(Pars.N-1)
    temp = [];
    for n_i = 0:(Pars.N-1)
        temp = [temp exp(sqrt(-1)*2*pi*k*(n_i/Pars.N))];
    end
    signal_ifft_matrix = [signal_ifft_matrix; signal_fft(k+1).*temp];
end

%% axis
t_axis = 0: 1/Pars.fc: (Pars.N-1)/Pars.fc;
f_axis = -Pars.fs/2: Pars.fs/(Pars.N-1) :Pars.fs/2;

%% time domain
figure
plot(t_axis, signalInter)
xlabel("Time (\mus)"); ylabel("Amplitude");
pbaspect([1 0.4 0.4])

exportgraphics(gcf, [Pars.image_folder_path, 'time_domain.png'], 'Resolution', 600);
saveas(gcf,[Pars.image_folder_path, 'time_domain.fig']);

%% 3D plot
[x,y] = meshgrid(t_axis, f_axis);

% Amplitude part
figure

if(Pars.plot_angle)
    RealPartFig = subplot(2,1,1);
end

surf(x, y, real(signal_ifft_matrix))
title('Amplitude')
xlabel("Time (\mus)"); ylabel("Frequency (MHz)"); zlabel("Amplitude")
colormap("sky") % "sky", "nebula", "summer"
colorbar
pbaspect([1 1 0.4])


% Angle
if(Pars.plot_angle)
    ImaginaryPartFig = subplot(2,1,2);
    surf(x, y, angle(signal_ifft_matrix))
    title('Angle')
    xlabel("Time (\mus)"); ylabel("Frequency (MHz)"); zlabel("Amplitude")
    colorbar
    pbaspect([1 1 0.4])

    % sync axis
    linkaxes([RealPartFig, ImaginaryPartFig],'xyz')
    Link = linkprop([RealPartFig, ImaginaryPartFig],{'CameraUpVector', 'CameraPosition', 'CameraTarget'});
    setappdata(gcf, 'StoreTheLink', Link);
end

exportgraphics(gcf, [Pars.image_folder_path, '3D.png'], 'Resolution', 600);
saveas(gcf,[Pars.image_folder_path, '3D.fig']);

%% x-y projection
% Amplitude part
figure

if(Pars.plot_angle)
    RealPartFig = subplot(2,1,1);
end

imagesc(t_axis, f_axis, real(signal_ifft_matrix))
title('Amplitude')
xlabel("Time (\mus)"); ylabel("Frequency (MHz)"); zlabel("Amplitude")
colormap("sky") % "sky", "nebula", "summer"
colorbar
pbaspect([1 1 1])

% Angle
if(Pars.plot_angle)
    ImaginaryPartFig = subplot(2,1,2);
    imagesc(t_axis, f_axis, angle(signal_ifft_matrix))
    title('Angle')
    xlabel("Time (\mus)"); ylabel("Frequency (MHz)"); zlabel("Amplitude")
    colorbar
    pbaspect([1 1 1])

    % sync axis
    linkaxes([RealPartFig, ImaginaryPartFig],'xyz')
    Link = linkprop([RealPartFig, ImaginaryPartFig],{'CameraUpVector', 'CameraPosition', 'CameraTarget'});
    setappdata(gcf, 'StoreTheLink', Link);
end

exportgraphics(gcf, [Pars.image_folder_path, 'xy_plane.png'], 'Resolution', 600);
saveas(gcf,[Pars.image_folder_path, 'xy_plane.fig']);