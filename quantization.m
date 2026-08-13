clc;
clear;
close all;

%% ============================================================
% EFFECT OF QUANTIZATION LEVELS ON IMAGE QUALITY
% 2, 4, 8, 16, 32, 64 and 128 Levels
%% ============================================================

%% 1. Select Input Image

[file, path] = uigetfile( ...
    {'*.jpg;*.jpeg;*.png;*.bmp;*.tif', ...
     'Image Files (*.jpg, *.png, *.bmp, *.tif)'}, ...
     'Select an Image');

if isequal(file,0)
    disp('No image selected.');
    return;
end

% Read selected image
img = imread(fullfile(path,file));


%% 2. Convert RGB Image to Grayscale

if size(img,3) == 3
    img = rgb2gray(img);
end

% Convert image to double [0,1]
img = im2double(img);


%% 3. Quantization Levels

levels = [2 4 8 16 32 64 128];


%% ============================================================
% 4. ORIGINAL + QUANTIZED IMAGES
%% ============================================================

figure('Color','w', ...
       'Position',[50 50 1500 850]);

%% Original Image

subplot(2,4,1)

imshow(img);

title('Original Image', ...
      'FontSize',18, ...
      'FontWeight','bold');

axis image off;


%% Quantized Images

for k = 1:length(levels)

    L = levels(k);

    % Uniform quantization
    img_q = round(img*(L-1))/(L-1);

    subplot(2,4,k+1)

    imshow(img_q);

    title(sprintf('%d Levels (%d-bit)', ...
        L,log2(L)), ...
        'FontSize',17, ...
        'FontWeight','bold');

    axis image off;

end


%% Overall title

sgtitle('Effect of Quantization Levels on Image Quality', ...
        'FontSize',23, ...
        'FontWeight','bold');


%% ============================================================
% 5. QUANTIZATION ERROR
%% ============================================================

figure('Color','w', ...
       'Position',[50 50 1500 850]);

for k = 1:length(levels)

    L = levels(k);

    % Quantized image
    img_q = round(img*(L-1))/(L-1);

    % Quantization error
    error_img = abs(img-img_q);

    subplot(2,4,k)

    imshow(error_img,[]);

    title(sprintf('%d Levels',L), ...
        'FontSize',17, ...
        'FontWeight','bold');

    axis image off;

end

sgtitle('Quantization Error at Different Levels', ...
        'FontSize',23, ...
        'FontWeight','bold');


%% ============================================================
% 6. QUANTIZATION INFORMATION
%% ============================================================

fprintf('\n');
fprintf('====================================================\n');
fprintf('          QUANTIZATION INFORMATION\n');
fprintf('====================================================\n');

fprintf('\n');
fprintf('Levels\tBits/sample\tStep Size\tMaximum Error\n');
fprintf('----------------------------------------------------\n');

for k = 1:length(levels)

    L = levels(k);

    n = log2(L);

    Delta = 1/(L-1);

    max_error = Delta/2;

    fprintf('%d\t%d\t\t%.6f\t%.6f\n', ...
        L,n,Delta,max_error);

end

fprintf('====================================================\n');