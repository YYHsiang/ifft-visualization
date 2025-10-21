Pars.fs= 200; % 200 Mhz
Pars.fc = 25; % 25 Mhz
Pars.N = 100;
Pars.add_sidelobe = true;
Pars.plot_real = 1; % 1: true. 0: false.
Pars.plot_angle = 1; % 1: true. 0: false.
Pars.plot_abs = 1; % 1: true. 0: false.
Pars.total_plot = Pars.plot_real + Pars.plot_angle + Pars.plot_abs;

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

    figure
    plot_count = 0; % control subplot position.
    fig_list = []; % the enable plots. for sync axis.
    
    % Real
    if(Pars.plot_real)
        plot_count = plot_count + 1;

        RealPartFig = subplot(Pars.total_plot,plot_count,1);
        surf(x, y, real(signal_ifft_matrix))
        title('Real')
        xlabel("Time (\mus)"); ylabel("Frequency (MHz)"); zlabel("Amplitude")
        colormap("sky") % "sky", "nebula", "summer"
        colorbar
        pbaspect([1 1 0.4])

        fig_list = [fig_list, RealPartFig];
    end

    % Angle
    if(Pars.plot_angle)
        plot_count = plot_count + 1;

        ImaginaryPartFig = subplot(Pars.total_plot,1,plot_count);
        surf(x, y, angle(signal_ifft_matrix))
        title('Angle')
        xlabel("Time (\mus)"); ylabel("Frequency (MHz)"); zlabel("Amplitude")
        colormap("sky") % "sky", "nebula", "summer"
        colorbar
        pbaspect([1 1 0.4])
    
        fig_list = [fig_list, ImaginaryPartFig];
    end

    % abs
    if(Pars.plot_abs)
        plot_count = plot_count + 1;

        AbsPartFig = subplot(Pars.total_plot,1,plot_count);
        surf(x, y, abs(signal_ifft_matrix))
        title('Abs')
        xlabel("Time (\mus)"); ylabel("Frequency (MHz)"); zlabel("Amplitude")
        colormap("sky") % "sky", "nebula", "summer"
        colorbar
        pbaspect([1 1 0.4])
    
        fig_list = [fig_list, AbsPartFig];
    end

    % sync axis
    linkaxes(fig_list,'xyz')
    Link = linkprop(fig_list,{'CameraUpVector', 'CameraPosition', 'CameraTarget'});
    setappdata(gcf, 'StoreTheLink', Link);
    
    exportgraphics(gcf, [Pars.image_folder_path, '3D.png'], 'Resolution', 600);
    saveas(gcf,[Pars.image_folder_path, '3D.fig']);
end

%% x-y projection
function plot_xy_projection(signal_ifft_matrix, t_axis, f_axis, Pars)    
    figure
    
    plot_count = 0; % control subplot position.
    fig_list = []; % the enable plots. for sync axis.

    % Real
    if(Pars.plot_real)
        plot_count = plot_count + 1;

        RealPartFig = subplot(Pars.total_plot,1,plot_count);
        imagesc(t_axis, f_axis, real(signal_ifft_matrix))
        title('Real')
        xlabel("Time (\mus)"); ylabel("Frequency (MHz)"); zlabel("Amplitude")
        colormap("sky") % "sky", "nebula", "summer"
        colorbar
        pbaspect([1 1 1])

        fig_list = [fig_list, RealPartFig];
    end

    % Angle
    if(Pars.plot_angle)
        plot_count = plot_count + 1;

        ImaginaryPartFig = subplot(Pars.total_plot,1,plot_count);
        imagesc(t_axis, f_axis, angle(signal_ifft_matrix))
        title('Angle')
        xlabel("Time (\mus)"); ylabel("Frequency (MHz)"); zlabel("Amplitude")
        colormap("sky") % "sky", "nebula", "summer"
        colorbar
        pbaspect([1 1 1])

        fig_list = [fig_list, ImaginaryPartFig];
    end

    % Abs
    if(Pars.plot_abs)
        plot_count = plot_count + 1;

        AbsPartFig = subplot(Pars.total_plot,1,plot_count);
        imagesc(t_axis, f_axis, abs(signal_ifft_matrix))
        title('Abs')
        xlabel("Time (\mus)"); ylabel("Frequency (MHz)"); zlabel("Amplitude")
        colormap("sky") % "sky", "nebula", "summer"
        colorbar
        pbaspect([1 1 1])

        fig_list = [fig_list, AbsPartFig];
    end

    % sync axis
    linkaxes(fig_list,'xyz')
    Link = linkprop(fig_list,{'CameraUpVector', 'CameraPosition', 'CameraTarget'});
    setappdata(gcf, 'StoreTheLink', Link);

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