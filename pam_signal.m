clc;
clear;
close all;

%% ============================================================
% PAM MODULATION AND DEMODULATION
%% ============================================================

%% Parameters

fm = 5;                 % Message frequency (Hz)
Am = 1;                 % Message amplitude

fs = 50;                % Sampling frequency (Hz)
Ts = 1/fs;              % Sampling period

Fs = 5000;              % Simulation sampling frequency
dt = 1/Fs;

t = 0:dt:1;             % Time axis

%% ============================================================
% 1. MESSAGE SIGNAL
%% ============================================================

m = Am*cos(2*pi*fm*t);


%% ============================================================
% 2. SAMPLING PULSE TRAIN
%% ============================================================

tau = 0.003;            % Pulse width

s = zeros(size(t));

for n = 0:floor(1/Ts)

    tn = n*Ts;

    index = (t >= tn) & (t < tn + tau);

    s(index) = 1;

end


%% ============================================================
% 3. PAM MODULATION
%
% x_PAM(t) = m(t) s(t)
%% ============================================================

pam = m .* s;


%% ============================================================
% 4. PLOT MESSAGE, SAMPLING PULSES AND PAM SIGNAL
%% ============================================================

figure('Color','w');

subplot(3,1,1)

plot(t,m,'b','LineWidth',2.5);
grid on;
box on;

xlabel('Time (s)');
ylabel('Amplitude');

title('Message Signal m(t)');

xlim([0 0.5]);


subplot(3,1,2)

area(t,s,...
    'FaceColor',[1 0.6 0.1],...
    'EdgeColor',[1 0.4 0]);

grid on;
box on;

xlabel('Time (s)');
ylabel('s(t)');

title('Sampling Pulse Train s(t)');

xlim([0 0.5]);
ylim([0 1.2]);


subplot(3,1,3)

plot(t,pam,...
    'Color',[0.55 0.1 0.8],...
    'LineWidth',2);

hold on;

plot(t,m,'k--','LineWidth',1);

grid on;
box on;

xlabel('Time (s)');
ylabel('Amplitude');

title('PAM Signal x_{PAM}(t) = m(t)s(t)');

legend('PAM signal','Message signal');

xlim([0 0.5]);


sgtitle('Pulse Amplitude Modulation (PAM)',...
    'FontSize',16,...
    'FontWeight','bold');


%% ============================================================
% 5. PAM DEMODULATION USING LOW-PASS FILTER
%% ============================================================

% PAM signal in frequency domain

N = length(pam);

PAM_F = fftshift(fft(pam));

f = (-N/2:N/2-1)*(Fs/N);


%% Ideal Low-Pass Filter

fc = 10;                % LPF cutoff frequency

H = abs(f) <= fc;


%% Apply LPF

REC_F = PAM_F .* H;


%% Convert back to time domain

recovered = real(ifft(ifftshift(REC_F)));


%% Normalize recovered signal

recovered = recovered/max(abs(recovered));


%% ============================================================
% 6. DEMODULATED SIGNAL
%% ============================================================

figure('Color','w');

plot(t,m,...
    'b',...
    'LineWidth',2.5);

hold on;

plot(t,recovered,...
    'r--',...
    'LineWidth',2);

grid on;
box on;

xlabel('Time (s)');
ylabel('Amplitude');

title('PAM Demodulation using Low-Pass Filter');

legend('Original Message m(t)',...
       'Recovered Signal \hat{m}(t)');

xlim([0 0.5]);


%% ============================================================
% 7. FREQUENCY SPECTRUM
%% ============================================================

figure('Color','w');

subplot(2,1,1)

plot(f,abs(PAM_F)/max(abs(PAM_F)),...
    'Color',[0.55 0.1 0.8],...
    'LineWidth',1.8);

grid on;
box on;

xlabel('Frequency (Hz)');
ylabel('|X_{PAM}(f)|');

title('Spectrum of PAM Signal');

xlim([-100 100]);


subplot(2,1,2)

plot(f,H,...
    'Color',[0.1 0.6 0.2],...
    'LineWidth',2.5);

grid on;
box on;

xlabel('Frequency (Hz)');
ylabel('H(f)');

title('Low-Pass Filter Response');

xlim([-100 100]);


sgtitle('PAM Demodulation in Frequency Domain',...
    'FontSize',16,...
    'FontWeight','bold');


%% ============================================================
% PARAMETERS
%% ============================================================

fprintf('\n========================================\n');
fprintf('       PAM SYSTEM PARAMETERS\n');
fprintf('========================================\n');

fprintf('Message frequency      = %.2f Hz\n',fm);
fprintf('Sampling frequency     = %.2f Hz\n',fs);
fprintf('Nyquist rate           = %.2f Hz\n',2*fm);
fprintf('Sampling period        = %.4f s\n',Ts);
fprintf('LPF cutoff frequency   = %.2f Hz\n',fc);

if fs >= 2*fm
    fprintf('\nCondition: fs >= 2fm\n');
    fprintf('Sampling condition is satisfied.\n');
    fprintf('Aliasing is avoided.\n');
else
    fprintf('\nCondition: fs < 2fm\n');
    fprintf('Aliasing may occur.\n');
end