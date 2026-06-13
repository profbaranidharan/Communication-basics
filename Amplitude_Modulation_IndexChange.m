clc;
clear;
close all;

%% Parameters
Ac = 2;                  % Carrier amplitude
Am = 2;                  % Message amplitude

% Modulation index
m = Am/Ac;               % Here m = 1 (Critical Modulation)

fc = 1000;               % Carrier frequency (Hz)
fm = 100;                % Message frequency (Hz)

Fs = 100000;             % Sampling frequency (Hz)
T = 0.02;                % Simulation time (s)

t = 0:1/Fs:T;

%% Normalized message signal
x = cos(2*pi*fm*t);

%% Message signal
message = Am*x;

%% Carrier signal
carrier = Ac*cos(2*pi*fc*t);

%% AM signal
am_signal = Ac*(1 + m*x).*cos(2*pi*fc*t);

%% Envelope
upper_env = Ac*(1 + m*x);
lower_env = -upper_env;

%% Plot
figure('Color','w','Position',[100 100 1200 800]);

%---------------------------------------------------------
% Message Signal
%---------------------------------------------------------
subplot(3,1,1)
plot(t*1000,message,'LineWidth',2.5)
grid on
box on
title('Message Signal','FontSize',18,'FontWeight','bold')
xlabel('Time (ms)','FontSize',14,'FontWeight','bold')
ylabel('Amplitude','FontSize',14,'FontWeight','bold')

%---------------------------------------------------------
% Carrier Signal
%---------------------------------------------------------
subplot(3,1,2)
plot(t*1000,carrier,'LineWidth',2)
grid on
box on
title('Carrier Signal','FontSize',18,'FontWeight','bold')
xlabel('Time (ms)','FontSize',14,'FontWeight','bold')
ylabel('Amplitude','FontSize',14,'FontWeight','bold')

%---------------------------------------------------------
% AM Signal
%---------------------------------------------------------
subplot(3,1,3)
plot(t*1000,am_signal,'LineWidth',2)
hold on
plot(t*1000,upper_env,'r--','LineWidth',2.5)
plot(t*1000,lower_env,'r--','LineWidth',2.5)

grid on
box on

title(sprintf('Modulation (A_m = %.1f, A_c = %.1f, m = %.1f)',Am,Ac,m),...
    'FontSize',18,'FontWeight','bold')

xlabel('Time (ms)','FontSize',14,'FontWeight','bold')
ylabel('Amplitude','FontSize',14,'FontWeight','bold')

legend('AM Signal','Upper Envelope','Lower Envelope',...
    'Location','best')

ylim([-2.5 2.5])