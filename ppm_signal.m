clc;
clear;
close all;

%% ============================================================
%              PPM MODULATION AND DEMODULATION
%          CLEAR POSITION VARIATION FOR PRESENTATION
%% ============================================================

%% PARAMETERS

Am = 1;                  % Message amplitude
fm = 1;                  % Message frequency (Hz)

Ts = 0.10;               % Sampling interval = 100 ms
Fs = 5000;               % Simulation sampling frequency

tau = 0.008;             % Constant pulse width = 8 ms

Kp = 0.045;              % Large position sensitivity

N = 20;                  % Number of samples


%% ============================================================
% 1. CONTINUOUS MESSAGE SIGNAL
%% ============================================================

t = 0:1/Fs:(N-1)*Ts;

m = Am*sin(2*pi*fm*t);


%% ============================================================
% 2. MESSAGE SAMPLES
%% ============================================================

tn = 0:Ts:(N-1)*Ts;

mn = Am*sin(2*pi*fm*tn);


%% ============================================================
% 3. PPM POSITION VARIATION
%
% Delta_t(n) = Kp*m(nTs)
%
% tp(n) = nTs + Delta_t(n)
%% ============================================================

delta_t = Kp*mn;

tp = tn + delta_t;


%% ============================================================
% DISPLAY POSITION SHIFT
%% ============================================================

fprintf('\nPPM Pulse Positions\n');
fprintf('---------------------------------------------\n');
fprintf('Sample\tReference\tShift\t\tActual\n');

for n = 1:N
    fprintf('%2d\t%8.3f\t%8.3f\t%8.3f\n',...
        n,tn(n),delta_t(n),tp(n));
end


%% ============================================================
% 4. GENERATE PPM SIGNAL
%% ============================================================

t_ppm = 0:1/Fs:(N-1)*Ts+Ts;

ppm = zeros(size(t_ppm));

for n = 1:N

    pulse_start = tp(n);
    pulse_end   = tp(n) + tau;

    index = (t_ppm >= pulse_start) & ...
            (t_ppm < pulse_end);

    ppm(index) = 1;

end


%% ============================================================
% FIGURE 1: PPM MODULATION
%% ============================================================

figure('Color','w',...
       'Position',[80 50 1250 900]);


%% ============================================================
% SUBPLOT 1: MESSAGE SIGNAL
%% ============================================================

subplot(3,1,1)

plot(t,m,...
    'LineWidth',3);

hold on;

stem(tn,mn,...
    'LineWidth',2,...
    'MarkerSize',7,...
    'MarkerFaceColor','auto');

grid on;
box on;

xlabel('Time (s)',...
    'FontSize',14,...
    'FontWeight','bold');

ylabel('Amplitude',...
    'FontSize',14,...
    'FontWeight','bold');

title('1. Message Signal and Sampling Points',...
    'FontSize',17,...
    'FontWeight','bold');

legend('Message Signal','Samples',...
    'FontSize',11,...
    'Location','northeast');

xlim([0 2]);
ylim([-1.25 1.25]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.3);


%% ============================================================
% SUBPLOT 2: REFERENCE VS SHIFTED POSITION
%% ============================================================

subplot(3,1,2)

hold on;

% Reference positions
for n = 1:N

    plot([tn(n) tn(n)],...
         [0 1],...
         '--',...
         'LineWidth',1.2);

end


% Position shift arrows
for n = 1:N

    plot([tn(n) tp(n)],...
         [0.55 0.55],...
         'LineWidth',2);

end


% Actual pulse positions
for n = 1:N

    rectangle(...
        'Position',[tp(n),0,tau,1],...
        'FaceColor',[0.75 0.20 0.75],...
        'EdgeColor',[0.20 0.05 0.25],...
        'LineWidth',1.5);

end


% Reference position markers
plot(tn,...
     ones(size(tn))*1.12,...
     'o',...
     'MarkerSize',6,...
     'LineWidth',1.5);


% Actual position markers
plot(tp,...
     ones(size(tp))*1.25,...
     's',...
     'MarkerSize',7,...
     'LineWidth',1.5);


grid on;
box on;

xlabel('Time (s)',...
    'FontSize',14,...
    'FontWeight','bold');

ylabel('Pulse Position',...
    'FontSize',14,...
    'FontWeight','bold');

title('2. Clear PPM Pulse Position Variation',...
    'FontSize',17,...
    'FontWeight','bold');

legend('Reference Position',...
       'Position Shift',...
       'PPM Pulse',...
       'Location','northwest');

xlim([0 2]);
ylim([-0.1 1.4]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.3);


%% ============================================================
% SUBPLOT 3: PPM SIGNAL
%% ============================================================

subplot(3,1,3)

plot(t_ppm,ppm,...
    'LineWidth',3);

grid on;
box on;

xlabel('Time (s)',...
    'FontSize',14,...
    'FontWeight','bold');

ylabel('Amplitude',...
    'FontSize',14,...
    'FontWeight','bold');

title('3. PPM Modulated Signal',...
    'FontSize',17,...
    'FontWeight','bold');

xlim([0 2]);
ylim([-0.15 1.2]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.3);


sgtitle('Pulse Position Modulation (PPM)',...
    'FontSize',21,...
    'FontWeight','bold');


%% ============================================================
% 5. PPM DEMODULATION
%% ============================================================

% Ideal pulse position detection

detected_tp = tp;


%% ============================================================
% 6. MEASURE POSITION DISPLACEMENT
%% ============================================================

detected_delta_t = detected_tp - tn;


%% ============================================================
% 7. RECOVER MESSAGE SAMPLES
%% ============================================================

recovered_samples = detected_delta_t/Kp;


%% ============================================================
% 8. RECONSTRUCT MESSAGE
%% ============================================================

recovered = interp1(...
    tn,...
    recovered_samples,...
    t,...
    'pchip',...
    'extrap');


%% ============================================================
% 9. LOW PASS FILTER
%% ============================================================

fc_lpf = 2;

[b,a] = butter(4,...
               fc_lpf/(Fs/2),...
               'low');

recovered_lpf = filtfilt(b,a,recovered);


%% ============================================================
% FIGURE 2: PPM DEMODULATION
%% ============================================================

figure('Color','w',...
       'Position',[80 50 1250 900]);


%% ============================================================
% SUBPLOT 1: RECEIVED PPM
%% ============================================================

subplot(4,1,1)

plot(t_ppm,ppm,...
    'LineWidth',3);

grid on;
box on;

ylabel('Amplitude',...
    'FontSize',13,...
    'FontWeight','bold');

title('1. Received PPM Signal',...
    'FontSize',16,...
    'FontWeight','bold');

xlim([0 2]);
ylim([-0.15 1.2]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.3);


%% ============================================================
% SUBPLOT 2: POSITION DETECTION
%% ============================================================

subplot(4,1,2)

stem(tn,...
     detected_delta_t,...
     'LineWidth',2,...
     'MarkerSize',7,...
     'MarkerFaceColor','auto');

grid on;
box on;

ylabel('\Delta t_n (s)',...
    'FontSize',13,...
    'FontWeight','bold');

title('2. Detected Pulse Position Shift',...
    'FontSize',16,...
    'FontWeight','bold');

xlim([0 2]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.3);


%% ============================================================
% SUBPLOT 3: RECOVERED SAMPLES
%% ============================================================

subplot(4,1,3)

stem(tn,...
     recovered_samples,...
     'LineWidth',2,...
     'MarkerSize',7,...
     'MarkerFaceColor','auto');

grid on;
box on;

ylabel('Amplitude',...
    'FontSize',13,...
    'FontWeight','bold');

title('3. Recovered Message Samples',...
    'FontSize',16,...
    'FontWeight','bold');

xlim([0 2]);
ylim([-1.25 1.25]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.3);


%% ============================================================
% SUBPLOT 4: ORIGINAL VS RECOVERED
%% ============================================================

subplot(4,1,4)

plot(t,m,...
    'LineWidth',3);

hold on;

plot(t,recovered_lpf,...
    '--',...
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
       'Location','northeast');

xlim([0 2]);
ylim([-1.25 1.25]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.3);


sgtitle('PPM Demodulation',...
    'FontSize',21,...
    'FontWeight','bold');


%% ============================================================
% DISPLAY EQUATIONS
%% ============================================================

fprintf('\n============================================\n');
fprintf('             PPM SYSTEM\n');
fprintf('============================================\n');

fprintf('\nPPM Modulation:\n');
fprintf('Delta_t(n) = Kp * m(nTs)\n');
fprintf('tp(n)      = nTs + Delta_t(n)\n');

fprintf('\nPPM Demodulation:\n');
fprintf('Delta_t(n) = tp(n) - nTs\n');
fprintf('m(nTs)     = Delta_t(n) / Kp\n');

fprintf('\nMaximum Position Variation = +/- %.3f s\n',Kp);

fprintf('============================================\n');