clc;
clear;
close all;

%% ============================================================
% COLORFUL VISUALIZATION OF SAMPLING
%
% x(t)  -> Message signal
% s(t)  -> Sampling function
% xs(t) -> Sampled signal
%
% xs(t) = x(t)s(t)
%% ============================================================

%% ---------------- PARAMETERS ----------------

fm = 5;                 % Message frequency (Hz)
A  = 1;                 % Message amplitude

fs = 20;                % Sampling frequency
Ts = 1/fs;              % Sampling period

tau = 0.02;             % Sampling pulse width

W = fm;                 % Signal bandwidth

dt = 0.0001;
t = -0.5:dt:0.5;


%% ---------------- COLORS ----------------

blue    = [0.00 0.35 0.95];     % Message
orange  = [0.95 0.40 0.05];     % Sampling function
purple  = [0.55 0.10 0.80];     % Sampled signal
green   = [0.05 0.65 0.25];     % Negative replicas
red     = [0.90 0.10 0.10];     % Positive replicas
cyan    = [0.00 0.70 0.75];     % Spectrum
yellow  = [1.00 0.75 0.05];     % Highlight


%% ============================================================
% 1. MESSAGE SIGNAL x(t)
%% ============================================================

x = A*cos(2*pi*fm*t);


%% ============================================================
% 2. SAMPLING FUNCTION s(t)
%% ============================================================

s = zeros(size(t));

for n = -50:50

    index = abs(t-n*Ts) <= tau/2;

    s(index) = 1;

end


%% ============================================================
% 3. SAMPLED SIGNAL
%
% xs(t) = x(t)s(t)
%% ============================================================

xs = x .* s;


%% ============================================================
% FIGURE 1
% TIME-DOMAIN SAMPLING PROCESS
%% ============================================================

figure('Name','Sampling Process - Time Domain',...
       'NumberTitle','off',...
       'Color','white',...
       'Position',[100 80 1200 850]);


%% ---- x(t) ----

subplot(3,1,1);

plot(t,x,...
    'Color',blue,...
    'LineWidth',2.8);

grid on;
box on;

xlabel('Time (s)','FontSize',12,'FontWeight','bold');
ylabel('Amplitude','FontSize',12,'FontWeight','bold');

title('\bf 1. Continuous-Time Message Signal x(t)',...
      'FontSize',14);

xlim([-0.3 0.3]);


%% ---- s(t) ----

subplot(3,1,2);

area(t,s,...
    'FaceColor',orange,...
    'FaceAlpha',0.55,...
    'EdgeColor',orange,...
    'LineWidth',1.2);

hold on;

plot(t,s,...
    'Color',orange,...
    'LineWidth',2);

grid on;
box on;

xlabel('Time (s)','FontSize',12,'FontWeight','bold');
ylabel('s(t)','FontSize',12,'FontWeight','bold');

title('\bf 2. Periodic Sampling Function s(t)',...
      'FontSize',14);

xlim([-0.3 0.3]);
ylim([-0.1 1.15]);


%% ---- xs(t) ----

subplot(3,1,3);

plot(t,x,...
    '--',...
    'Color',[0.65 0.65 0.65],...
    'LineWidth',1.2);

hold on;

stem(t(1:20:end),...
     xs(1:20:end),...
     'Color',purple,...
     'Marker','o',...
     'MarkerFaceColor',purple,...
     'LineWidth',1.2,...
     'MarkerSize',3);

grid on;
box on;

xlabel('Time (s)','FontSize',12,'FontWeight','bold');
ylabel('x_s(t)','FontSize',12,'FontWeight','bold');

title('\bf 3. Sampled Signal x_s(t) = x(t)s(t)',...
      'FontSize',14);

xlim([-0.3 0.3]);

legend('Original x(t)','Samples x(nT_s)',...
       'Location','northeast');


sgtitle('\bf Sampling Process in the Time Domain',...
        'FontSize',18);


%% ============================================================
% FOURIER TRANSFORM
%% ============================================================

N = length(t);

f = (-N/2:N/2-1)/(N*dt);

X  = fftshift(fft(x))*dt;
S  = fftshift(fft(s))*dt;
Xs = fftshift(fft(xs))*dt;

Xmag  = abs(X);
Smag  = abs(S);
Xsmag = abs(Xs);


%% ============================================================
% NORMALIZE SPECTRA
%% ============================================================

Xmag  = Xmag/max(Xmag);
Smag  = Smag/max(Smag);
Xsmag = Xsmag/max(Xsmag);


%% ============================================================
% FIGURE 2
% FREQUENCY DOMAIN
%% ============================================================

figure('Name','Sampling Process - Frequency Domain',...
       'NumberTitle','off',...
       'Color','white',...
       'Position',[100 80 1200 850]);


%% ---- X(f) ----

subplot(3,1,1);

area(f,Xmag,...
     'FaceColor',blue,...
     'FaceAlpha',0.30,...
     'EdgeColor',blue,...
     'LineWidth',2);

hold on;

plot(f,Xmag,...
     'Color',blue,...
     'LineWidth',2.5);

grid on;
box on;

xlabel('Frequency (Hz)','FontSize',12,'FontWeight','bold');
ylabel('|X(f)|','FontSize',12,'FontWeight','bold');

title('\bf 1. Original Spectrum X(f)',...
      'FontSize',14);

xlim([-50 50]);


%% ---- S(f) ----

subplot(3,1,2);

plot(f,Smag,...
     'Color',orange,...
     'LineWidth',1.8);

grid on;
box on;

xlabel('Frequency (Hz)','FontSize',12,'FontWeight','bold');
ylabel('|S(f)|','FontSize',12,'FontWeight','bold');

title('\bf 2. Spectrum of Sampling Function S(f)',...
      'FontSize',14);

xlim([-100 100]);


%% ---- Xs(f) ----

subplot(3,1,3);

area(f,Xsmag,...
     'FaceColor',purple,...
     'FaceAlpha',0.25,...
     'EdgeColor',purple,...
     'LineWidth',1.5);

hold on;

plot(f,Xsmag,...
     'Color',purple,...
     'LineWidth',2.5);

grid on;
box on;

xlabel('Frequency (Hz)','FontSize',12,'FontWeight','bold');
ylabel('|X_s(f)|','FontSize',12,'FontWeight','bold');

title('\bf 3. Sampled Spectrum X_s(f)',...
      'FontSize',14);

xlim([-100 100]);


sgtitle('\bf Frequency-Domain Effect of Sampling',...
        'FontSize',18);


%% ============================================================
% FIGURE 3
% SPECTRAL REPLICATION - CLEAR VISUALIZATION
%% ============================================================

figure('Name','Spectral Replication',...
       'NumberTitle','off',...
       'Color','white',...
       'Position',[100 100 1200 600]);

hold on;


%% Original spectrum

plot(f,Xmag,...
    'Color',blue,...
    'LineWidth',3);


%% Spectral replicas

for k = -4:4

    if k ~= 0

        Xshift = max(1-abs(f-k*fs)/W,0);

        if k < 0

            plot(f,Xshift,...
                'Color',green,...
                'LineWidth',2);

        else

            plot(f,Xshift,...
                'Color',red,...
                'LineWidth',2);

        end

    end

end


%% Sampling frequency markers

xline(fs,...
      '--',...
      'Color',red,...
      'LineWidth',1.5);

xline(-fs,...
      '--',...
      'Color',green,...
      'LineWidth',1.5);


%% Bandwidth markers

xline(W,...
      ':',...
      'Color',blue,...
      'LineWidth',1.5);

xline(-W,...
      ':',...
      'Color',blue,...
      'LineWidth',1.5);


%% Labels

text(0,1.08,...
     'Original X(f)',...
     'Color',blue,...
     'FontSize',13,...
     'FontWeight','bold',...
     'HorizontalAlignment','center');

text(fs,1.08,...
     'X(f-f_s)',...
     'Color',red,...
     'FontSize',12,...
     'FontWeight','bold',...
     'HorizontalAlignment','center');

text(-fs,1.08,...
     'X(f+f_s)',...
     'Color',green,...
     'FontSize',12,...
     'FontWeight','bold',...
     'HorizontalAlignment','center');


grid on;
box on;

xlabel('Frequency (Hz)',...
       'FontSize',13,...
       'FontWeight','bold');

ylabel('Normalized Magnitude',...
       'FontSize',13,...
       'FontWeight','bold');

title('\bf Spectral Replication Produced by Sampling',...
      'FontSize',17);

xlim([-60 60]);
ylim([0 1.25]);


%% ============================================================
% SAMPLING INFORMATION
%% ============================================================

annotation('textbox',...
    [0.65 0.72 0.25 0.15],...
    'String',{...
    ['W = ',num2str(W),' Hz'],...
    ['f_s = ',num2str(fs),' Hz'],...
    ['2W = ',num2str(2*W),' Hz'],...
    ['f_s > 2W  \rightarrow  No Aliasing']},...
    'FontSize',11,...
    'FontWeight','bold',...
    'BackgroundColor',[1 1 0.85],...
    'EdgeColor',yellow,...
    'LineWidth',1.5);


%% ============================================================
% DISPLAY PARAMETERS
%% ============================================================

fprintf('\n============================================\n');
fprintf('       SAMPLING PROCESS\n');
fprintf('============================================\n');

fprintf('Message frequency  : %.2f Hz\n',fm);
fprintf('Bandwidth W        : %.2f Hz\n',W);
fprintf('Sampling frequency : %.2f Hz\n',fs);
fprintf('Sampling period    : %.4f s\n',Ts);
fprintf('Nyquist rate       : %.2f Hz\n',2*W);

if fs > 2*W

    fprintf('\nfs > 2W : No spectral overlap\n');

elseif fs == 2*W

    fprintf('\nfs = 2W : Nyquist-rate sampling\n');

else

    fprintf('\nfs < 2W : Aliasing occurs\n');

end