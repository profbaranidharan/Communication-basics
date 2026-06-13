%% Amplitude Modulation (AM) - Time and Frequency Domain Analysis
% Author: ChatGPT
% Description:
%   1. Generates message signal
%   2. Generates carrier signal
%   3. Generates AM signal
%   4. Plots time-domain waveforms
%   5. Computes and plots frequency-domain spectrum using FFT

clc;
clear;
close all;

%% Parameters

Ac = 1;                 % Carrier amplitude
Am = 0.8;               % Message amplitude

fc = 1000;              % Carrier frequency (Hz)
fm = 100;               % Message frequency (Hz)

mu = Am/Ac;             % Modulation index

Fs = 100000;            % Sampling frequency (Hz)
T = 0.05;               % Simulation time (s)

t = 0:1/Fs:T-1/Fs;

%% Message Signal

m = Am*cos(2*pi*fm*t);

%% Carrier Signal

c = Ac*cos(2*pi*fc*t);

%% Amplitude Modulated Signal

s = Ac*(1 + mu*cos(2*pi*fm*t)).*cos(2*pi*fc*t);

%% ---------------- Time Domain ----------------

figure('Color','w','Position',[100 100 1200 800]);

subplot(3,1,1)

plot(t*1000,m,'LineWidth',2.5)

grid on
box on

title('Message Signal','FontSize',18,'FontWeight','bold')
xlabel('Time (ms)','FontSize',15)
ylabel('Amplitude','FontSize',15)

subplot(3,1,2)

plot(t*1000,c,'LineWidth',2)

grid on
box on

title('Carrier Signal','FontSize',18,'FontWeight','bold')
xlabel('Time (ms)','FontSize',15)
ylabel('Amplitude','FontSize',15)

subplot(3,1,3)

plot(t*1000,s,'b','LineWidth',2)

hold on

upper = Ac*(1 + mu*cos(2*pi*fm*t));
lower = -upper;

plot(t*1000,upper,'r--','LineWidth',2.5)
plot(t*1000,lower,'r--','LineWidth',2.5)

grid on
box on

title(sprintf('AM Signal (Modulation Index = %.2f)',mu), ...
    'FontSize',18,'FontWeight','bold')

xlabel('Time (ms)','FontSize',15)
ylabel('Amplitude','FontSize',15)

legend('AM Signal','Upper Envelope','Lower Envelope',...
    'Location','best')

%% ---------------- Frequency Domain ----------------

N = length(s);

S = fftshift(fft(s))/N;

f = (-N/2:N/2-1)*(Fs/N);

figure('Color','w','Position',[200 100 1100 500]);

plot(f,abs(S),'LineWidth',2.5)

grid on
box on

title('Magnitude Spectrum of AM Signal',...
    'FontSize',18,'FontWeight','bold')

xlabel('Frequency (Hz)','FontSize',15)
ylabel('|S(f)|','FontSize',15)

xlim([-1500 1500])

%% ---------------- Ideal Line Spectrum ----------------

figure('Color','w','Position',[250 150 1000 450]);

freq = [fc-fm fc fc+fm];
amp  = [mu*Ac/2 Ac mu*Ac/2];

stem(freq,amp,'filled','LineWidth',2.5)

hold on

stem(-freq,amp,'filled','LineWidth',2.5)

grid on
box on

title('Ideal Frequency Spectrum of AM Signal',...
    'FontSize',18,'FontWeight','bold')

xlabel('Frequency (Hz)','FontSize',15)
ylabel('Amplitude','FontSize',15)

text(fc-fm,amp(1)+0.05,'LSB','FontSize',12,...
    'HorizontalAlignment','center')

text(fc,amp(2)+0.05,'Carrier','FontSize',12,...
    'HorizontalAlignment','center')

text(fc+fm,amp(3)+0.05,'USB','FontSize',12,...
    'HorizontalAlignment','center')

xlim([-1500 1500])
ylim([0 1.3])