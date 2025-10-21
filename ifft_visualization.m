Pars.fs= 200; % 200 Mhz
Pars.fc = 25; % 25 Mhz
Pars.N = 100;
Pars.add_sidelobe = false;
Pars.plot_angle = false;

%% Output image folder path
Pars.image_folder_path = './results/';
[status,msg] = mkdir(Pars.image_folder_path);

%% time domain
function plot_time_domain(signal, t_axis, Pars)
    figure
    plot(t_axis, signal)
    xlabel("Time (\mus)"); ylabel("Amplitude");
    pbaspect([1 0.4 0.4])
    
    exportgraphics(gcf, [Pars.image_folder_path, 'time_domain.png'], 'Resolution', 600);
    saveas(gcf,[Pars.image_folder_path, 'time_domain.fig']);
end

%% 3D plot
function plot_3D(signal_ifft_matrix, t_axis, f_axis, Pars)    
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

end

%% x-y projection
function plot_xy_projection(signal_ifft_matrix, t_axis, f_axis, Pars)    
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
end

%% fft
function signal_ifft_matrix = ifft_matrix(input_signal, Pars)
    signal_fft = fftshift(fft(input_signal));
    signal_ifft_matrix = [];
    
    for k = 0:(Pars.N-1)
        temp = [];
        for n_i = 0:(Pars.N-1)
            temp = [temp exp(sqrt(-1)*2*pi*k*(n_i/Pars.N))];
        end
        signal_ifft_matrix = [signal_ifft_matrix; signal_fft(k+1).*temp];
    end
end

%% Signal with sidelobe interference
signal = zeros([1 Pars.N]);
signal(floor(Pars.N/2) + 1) = 1; % mainlobe
if(Pars.add_sidelobe)
    signal(floor(Pars.N/2) + 3) = 0.5; % sidelobe
end

signal_ifft_matrix = ifft_matrix(signal, Pars);

%% axis
t_axis = 0: 1/Pars.fc: (Pars.N-1)/Pars.fc;
f_axis = -Pars.fs/2: Pars.fs/(Pars.N-1) :Pars.fs/2;

%% plot
plot_time_domain(signal, t_axis, Pars);
plot_3D(signal_ifft_matrix, t_axis, f_axis, Pars);
plot_xy_projection(signal_ifft_matrix, t_axis, f_axis, Pars);

%% Gaussian pulse (transducer)
Pars.fc = 25;
Pars.fs = 200; % digital sampling frequency in MHz
Pars.bw = 0.65; %0.75
Pars.soundv = 1.54;
Pars.awgn_SNR = NaN; % set Noise() SNR. unit: dB. use NaN to disable Noise().

tc = gauspuls('cutoff',Pars.fc,Pars.bw,[],-40);
t = -tc : 1/Pars.fs : tc; 
signal = gauspuls(t,Pars.fc,Pars.bw);

Pars.N = length(signal);

signal_ifft_matrix = ifft_matrix(signal, Pars);

%% axis
t_axis = 0: 1/Pars.fc: (Pars.N-1)/Pars.fc;
f_axis = -Pars.fs/2: Pars.fs/(Pars.N-1) :Pars.fs/2;

%% plot
plot_time_domain(signal, t_axis, Pars);
plot_3D(signal_ifft_matrix, t_axis, f_axis, Pars);
plot_xy_projection(signal_ifft_matrix, t_axis, f_axis, Pars);