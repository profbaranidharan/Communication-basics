clc;
clear;
close all;

%% ============================================================
%             PWM MODULATION AND DEMODULATION
%        Presentation-Quality MATLAB Visualization
%% ============================================================

%% Parameters

Am = 1;                 % Message amplitude
fm = 5;                 % Message frequency (Hz)

Ac = 1;                 % Carrier amplitude
fc = 50;                % Carrier frequency (Hz)

Fs = 5000;              % Simulation sampling frequency
t = 0:1/Fs:1;           % Time vector

%% ============================================================
% 1. MESSAGE SIGNAL
%% ============================================================

m = Am*sin(2*pi*fm*t);


%% ============================================================
% 2. TRIANGULAR CARRIER SIGNAL
%% ============================================================

carrier = Ac*sawtooth(2*pi*fc*t,0.5);


%% ============================================================
% 3. PWM MODULATION
%% ============================================================

pwm = double(m > carrier);


%% ============================================================
% FIGURE 1
% MESSAGE, CARRIER AND PWM SIGNAL
% THREE SEPARATE SUBPLOTS
%% ============================================================

figure('Color','w',...
       'Position',[100 80 1200 800]);

%% ---------------- MESSAGE SIGNAL ----------------

subplot(3,1,1)

plot(t,m,...
    'Color',[0.00 0.45 0.74],...
    'LineWidth',3);

grid on;
box on;

xlabel('Time (s)','FontSize',13,'FontWeight','bold');
ylabel('Amplitude','FontSize',13,'FontWeight','bold');

title('1. Message Signal m(t)',...
    'FontSize',16,...
    'FontWeight','bold');

xlim([0 0.4]);
ylim([-1.2 1.2]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.2,...
    'FontWeight','bold');


%% ---------------- CARRIER SIGNAL ----------------

subplot(3,1,2)

plot(t,carrier,...
    'Color',[0.85 0.33 0.10],...
    'LineWidth',2.5);

grid on;
box on;

xlabel('Time (s)','FontSize',13,'FontWeight','bold');
ylabel('Amplitude','FontSize',13,'FontWeight','bold');

title('2. Triangular Carrier Signal c(t)',...
    'FontSize',16,...
    'FontWeight','bold');

xlim([0 0.4]);
ylim([-1.2 1.2]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.2,...
    'FontWeight','bold');


%% ---------------- PWM SIGNAL ----------------

subplot(3,1,3)

plot(t,pwm,...
    'Color',[0.49 0.18 0.56],...
    'LineWidth',2.5);

grid on;
box on;

xlabel('Time (s)','FontSize',13,'FontWeight','bold');
ylabel('Amplitude','FontSize',13,'FontWeight','bold');

title('3. PWM Modulated Signal',...
    'FontSize',16,...
    'FontWeight','bold');

xlim([0 0.4]);
ylim([-0.2 1.2]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.2,...
    'FontWeight','bold');


sgtitle('Pulse Width Modulation (PWM) Generation',...
    'FontSize',20,...
    'FontWeight','bold');


%% ============================================================
% FIGURE 2
% PWM DEMODULATION
%% ============================================================

%% Low-Pass Filter

fc_lpf = 10;

[b,a] = butter(4,fc_lpf/(Fs/2),'low');

demodulated = filtfilt(b,a,pwm);


%% Remove DC Component

demodulated = demodulated - mean(demodulated);

%% Normalize

demodulated = demodulated/max(abs(demodulated));


%% ============================================================
% FIGURE 2
% DEMODULATION PROCESS
%% ============================================================

figure('Color','w',...
       'Position',[100 80 1200 850]);


%% ---------------- PWM SIGNAL ----------------

subplot(4,1,1)

plot(t,pwm,...
    'Color',[0.49 0.18 0.56],...
    'LineWidth',2.5);

grid on;
box on;

ylabel('Amplitude',...
    'FontSize',13,...
    'FontWeight','bold');

title('1. PWM Signal',...
    'FontSize',16,...
    'FontWeight','bold');

xlim([0 0.4]);
ylim([-0.2 1.2]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.2,...
    'FontWeight','bold');


%% ---------------- DEMODULATOR OUTPUT ----------------

subplot(4,1,2)

plot(t,demodulated,...
    'Color',[0.00 0.60 0.50],...
    'LineWidth',3);

grid on;
box on;

ylabel('Amplitude',...
    'FontSize',13,...
    'FontWeight','bold');

title('2. PWM Demodulator Output',...
    'FontSize',16,...
    'FontWeight','bold');

xlim([0 0.4]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.2,...
    'FontWeight','bold');


%% ---------------- LOW-PASS FILTER OUTPUT ----------------

subplot(4,1,3)

plot(t,demodulated,...
    'Color',[0.93 0.49 0.13],...
    'LineWidth',3);

grid on;
box on;

ylabel('Amplitude',...
    'FontSize',13,...
    'FontWeight','bold');

title('3. Signal After Low-Pass Filter',...
    'FontSize',16,...
    'FontWeight','bold');

xlim([0 0.4]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.2,...
    'FontWeight','bold');


%% ---------------- ORIGINAL VS RECOVERED ----------------

subplot(4,1,4)

plot(t,m,...
    'Color',[0.00 0.45 0.74],...
    'LineWidth',3);

hold on;

plot(t,demodulated,...
    '--',...
    'Color',[0.85 0.10 0.10],...
    'LineWidth',2.5);

grid on;
box on;

xlabel('Time (s)',...
    'FontSize',13,...
    'FontWeight','bold');

ylabel('Amplitude',...
    'FontSize',13,...
    'FontWeight','bold');

title('4. Original and Recovered Message',...
    'FontSize',16,...
    'FontWeight','bold');

legend('Original Message',...
       'Recovered Message',...
       'FontSize',12,...
       'Location','northeast');

xlim([0 0.4]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.2,...
    'FontWeight','bold');


sgtitle('PWM Demodulation Using Low-Pass Filter',...
    'FontSize',20,...
    'FontWeight','bold');


%% ============================================================
% DISPLAY PARAMETERS
%% ============================================================

fprintf('\n============================================\n');
fprintf('       PWM MODULATION & DEMODULATION\n');
fprintf('============================================\n');

fprintf('Message frequency       = %.2f Hz\n',fm);
fprintf('Carrier frequency       = %.2f Hz\n',fc);
fprintf('Sampling frequency      = %.2f Hz\n',Fs);
fprintf('LPF cutoff frequency    = %.2f Hz\n',fc_lpf);

fprintf('\nPWM Generation:\n');
fprintf('Message > Carrier  --> PWM = 1\n');
fprintf('Message <= Carrier --> PWM = 0\n');

fprintf('\nDemodulation Flow:\n');
fprintf('PWM --> Demodulator --> LPF --> Recovered Message\n');

fprintf('============================================\n');