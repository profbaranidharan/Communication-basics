clc;
clear;
close all;

%% ============================================================
%              PCM MODULATION AND DEMODULATION
% =============================================================

%% PARAMETERS

Am = 1;                  % Message amplitude
fm = 2;                  % Message frequency (Hz)

Fs = 10000;              % Simulation frequency
fs = 20;                 % Sampling frequency

nbits = 3;               % Number of bits/sample
L = 2^nbits;             % Number of quantization levels

T = 1/fm;

%% ============================================================
% 1. ORIGINAL MESSAGE SIGNAL
% ============================================================

t = 0:1/Fs:2*T;

x = Am*sin(2*pi*fm*t);


%% ============================================================
% 2. SAMPLING
% ============================================================

Ts = 1/fs;

ts = 0:Ts:2*T;

xs = Am*sin(2*pi*fm*ts);


%% ============================================================
% 3. QUANTIZATION
% ============================================================

Vmax = Am;
Vmin = -Am;

Delta = (Vmax-Vmin)/L;

% Quantization levels
q_levels = Vmin + Delta/2 : Delta : Vmax-Delta/2;

% Find nearest quantization level
xq = zeros(size(xs));

for k = 1:length(xs)

    [~,index] = min(abs(q_levels-xs(k)));

    xq(k) = q_levels(index);

end


%% ============================================================
% 4. ENCODING
% ============================================================

% Find index of each quantized level
quant_index = zeros(size(xq));

for k = 1:length(xq)

    [~,quant_index(k)] = min(abs(q_levels-xq(k)));

end

% Convert decimal levels to binary codes
binary_codes = dec2bin(quant_index-1,nbits);

% Convert binary matrix into serial PCM bit stream
pcm_bits = binary_codes';

pcm_bits = pcm_bits(:)';

pcm_bits = pcm_bits - '0';


%% ============================================================
% DISPLAY PCM INFORMATION
% ============================================================

fprintf('\n');
fprintf('============================================\n');
fprintf('              PCM PARAMETERS\n');
fprintf('============================================\n');

fprintf('Message frequency       = %.2f Hz\n',fm);
fprintf('Sampling frequency      = %.2f Hz\n',fs);
fprintf('Bits per sample         = %d\n',nbits);
fprintf('Quantization levels     = %d\n',L);
fprintf('Quantization step       = %.4f V\n',Delta);
fprintf('PCM bit rate            = %.2f bits/sec\n',nbits*fs);

fprintf('\nQuantization Levels:\n');
disp(q_levels);

fprintf('Binary Codes:\n');

for k = 1:length(xq)

    fprintf('Sample %2d : %+.3f V  ->  %s\n',...
        k,xs(k),binary_codes(k,:));

end


%% ============================================================
% FIGURE 1: PCM MODULATOR
% ============================================================

figure('Color','w',...
       'Position',[80 40 1250 900]);


%% ------------------------------------------------------------
% SUBPLOT 1: MESSAGE SIGNAL
% ------------------------------------------------------------

subplot(4,1,1)

plot(t,x,...
    'LineWidth',3);

hold on;

stem(ts,xs,...
    'LineWidth',1.8,...
    'MarkerSize',6,...
    'MarkerFaceColor','auto');

grid on;
box on;

xlabel('Time (s)',...
    'FontSize',13,...
    'FontWeight','bold');

ylabel('Amplitude',...
    'FontSize',13,...
    'FontWeight','bold');

title('1. Analog Message Signal and Samples',...
    'FontSize',16,...
    'FontWeight','bold');

legend('Message Signal','Samples',...
    'Location','northeast');

xlim([0 1]);

ylim([-1.2 1.2]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.2);


%% ------------------------------------------------------------
% SUBPLOT 2: QUANTIZED SIGNAL
% ------------------------------------------------------------

subplot(4,1,2)

plot(t,x,...
    'LineWidth',2);

hold on;

stairs(ts,xq,...
    'LineWidth',3);

stem(ts,xq,...
    'LineWidth',1.5,...
    'MarkerSize',6,...
    'MarkerFaceColor','auto');

grid on;
box on;

xlabel('Time (s)',...
    'FontSize',13,...
    'FontWeight','bold');

ylabel('Amplitude',...
    'FontSize',13,...
    'FontWeight','bold');

title('2. Quantized Signal',...
    'FontSize',16,...
    'FontWeight','bold');

legend('Original Signal',...
       'Quantized Signal',...
       'Quantized Samples',...
       'Location','northeast');

xlim([0 1]);

ylim([-1.2 1.2]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.2);


%% ------------------------------------------------------------
% SUBPLOT 3: BINARY CODES
% ------------------------------------------------------------

subplot(4,1,3)

stem(ts,...
     quant_index-1,...
     'LineWidth',2,...
     'MarkerSize',7,...
     'MarkerFaceColor','auto');

grid on;
box on;

xlabel('Time (s)',...
    'FontSize',13,...
    'FontWeight','bold');

ylabel('Level Index',...
    'FontSize',13,...
    'FontWeight','bold');

title(['3. Quantization Levels (' num2str(nbits) ...
       '-bit Encoding)'],...
       'FontSize',16,...
       'FontWeight','bold');

xlim([0 1]);

ylim([-1 L]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.2);


%% ------------------------------------------------------------
% SUBPLOT 4: PCM BIT STREAM
% ------------------------------------------------------------

subplot(4,1,4)

bit_time = 0:length(pcm_bits)-1;

stairs(bit_time,...
       pcm_bits,...
       'LineWidth',3);

grid on;
box on;

xlabel('Bit Number',...
    'FontSize',13,...
    'FontWeight','bold');

ylabel('Bit',...
    'FontSize',13,...
    'FontWeight','bold');

title('4. PCM Encoded Binary Bit Stream',...
    'FontSize',16,...
    'FontWeight','bold');

ylim([-0.2 1.2]);

xlim([0 length(pcm_bits)]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.2,...
    'YTick',[0 1]);


sgtitle('PCM Modulator',...
    'FontSize',21,...
    'FontWeight','bold');


%% ============================================================
%              PCM DEMODULATOR
% ============================================================

%% 5. SERIAL-TO-PARALLEL CONVERSION

received_bits = pcm_bits;

num_samples = floor(length(received_bits)/nbits);

received_bits = received_bits(1:num_samples*nbits);

received_matrix = reshape(...
    received_bits,...
    nbits,...
    num_samples)';


%% ============================================================
% 6. BINARY DECODING
% ============================================================

decoded_index = zeros(num_samples,1);

for k = 1:num_samples

    binary_string = char(received_matrix(k,:)+'0');

    decoded_index(k) = bin2dec(binary_string);

end


%% ============================================================
% 7. CONVERT CODE TO QUANTIZED AMPLITUDE
% ============================================================

decoded_samples = q_levels(decoded_index+1);


%% ============================================================
% 8. DAC / RECONSTRUCTION
% ============================================================

t_rec = t;

reconstructed = interp1(...
    ts,...
    decoded_samples,...
    t_rec,...
    'linear',...
    'extrap');


%% ============================================================
% 9. SIMPLE LOW-PASS FILTER
% ============================================================

% Moving-average smoothing for visualization
filter_length = round(Fs/(4*fm));

if mod(filter_length,2) == 0
    filter_length = filter_length + 1;
end

b = ones(1,filter_length)/filter_length;

reconstructed_lpf = filter(b,1,reconstructed);

% Remove initial transient
reconstructed_lpf = ...
    [reconstructed_lpf(filter_length:end),...
     repmat(reconstructed_lpf(end),...
     1,filter_length-1)];

reconstructed_lpf = reconstructed_lpf(1:length(t));


%% ============================================================
% FIGURE 2: PCM DEMODULATOR
% ============================================================

figure('Color','w',...
       'Position',[80 40 1250 900]);


%% ------------------------------------------------------------
% SUBPLOT 1: RECEIVED PCM
% ------------------------------------------------------------

subplot(4,1,1)

stairs(0:length(received_bits)-1,...
       received_bits,...
       'LineWidth',3);

grid on;
box on;

xlabel('Bit Number',...
    'FontSize',13,...
    'FontWeight','bold');

ylabel('Bit',...
    'FontSize',13,...
    'FontWeight','bold');

title('1. Received PCM Bit Stream',...
    'FontSize',16,...
    'FontWeight','bold');

ylim([-0.2 1.2]);

xlim([0 length(received_bits)]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.2,...
    'YTick',[0 1]);


%% ------------------------------------------------------------
% SUBPLOT 2: DECODED SAMPLES
% ------------------------------------------------------------

subplot(4,1,2)

stem(ts(1:num_samples),...
     decoded_samples,...
     'LineWidth',2,...
     'MarkerSize',7,...
     'MarkerFaceColor','auto');

grid on;
box on;

xlabel('Time (s)',...
    'FontSize',13,...
    'FontWeight','bold');

ylabel('Amplitude',...
    'FontSize',13,...
    'FontWeight','bold');

title('2. Decoded Quantized Samples',...
    'FontSize',16,...
    'FontWeight','bold');

xlim([0 1]);

ylim([-1.2 1.2]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.2);


%% ------------------------------------------------------------
% SUBPLOT 3: DAC OUTPUT
% ------------------------------------------------------------

subplot(4,1,3)

stairs(ts(1:num_samples),...
       decoded_samples,...
       'LineWidth',3);

grid on;
box on;

xlabel('Time (s)',...
    'FontSize',13,...
    'FontWeight','bold');

ylabel('Amplitude',...
    'FontSize',13,...
    'FontWeight','bold');

title('3. DAC Output (Staircase Signal)',...
    'FontSize',16,...
    'FontWeight','bold');

xlim([0 1]);

ylim([-1.2 1.2]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.2);


%% ------------------------------------------------------------
% SUBPLOT 4: ORIGINAL VS RECOVERED
% ------------------------------------------------------------

subplot(4,1,4)

plot(t,x,...
    'LineWidth',3);

hold on;

plot(t,reconstructed_lpf,...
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

title('4. Original and Reconstructed Message',...
    'FontSize',16,...
    'FontWeight','bold');

legend('Original Message',...
       'Recovered Message',...
       'Location','northeast');

xlim([0 1]);

ylim([-1.2 1.2]);

set(gca,...
    'FontSize',12,...
    'LineWidth',1.2);


sgtitle('PCM Demodulator',...
    'FontSize',21,...
    'FontWeight','bold');


%% ============================================================
% DISPLAY PCM FLOW
% ============================================================

fprintf('\n============================================\n');
fprintf('              PCM SYSTEM FLOW\n');
fprintf('============================================\n');

fprintf('\nTRANSMITTER:\n');
fprintf('Analog Signal\n');
fprintf('     ↓\n');
fprintf('Sampling\n');
fprintf('     ↓\n');
fprintf('Quantization\n');
fprintf('     ↓\n');
fprintf('Encoding\n');
fprintf('     ↓\n');
fprintf('PCM Bit Stream\n');

fprintf('\nRECEIVER:\n');
fprintf('PCM Bit Stream\n');
fprintf('     ↓\n');
fprintf('Decoding\n');
fprintf('     ↓\n');
fprintf('D/A Conversion\n');
fprintf('     ↓\n');
fprintf('Low-Pass Filtering\n');
fprintf('     ↓\n');
fprintf('Reconstructed Signal\n');

fprintf('\n============================================\n');