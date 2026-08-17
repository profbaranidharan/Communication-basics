%% ============================================================
% CHANNEL UTILIZATION: WITHOUT TDM vs WITH TDM
% Demonstration using three bursty message sources
% =============================================================

clc;
clear;
close all;

%% Parameters
N = 3;                  % Number of message sources
numSlots = 60;          % Total available time slots

%% ------------------------------------------------------------
% Activity of three sources
% 1 = source has data
% 0 = source is idle
% ------------------------------------------------------------

source1 = [ones(1,15) zeros(1,10) ones(1,20) zeros(1,15)];

source2 = [zeros(1,8) ones(1,17) zeros(1,15) ones(1,12) zeros(1,8)];

source3 = [zeros(1,5) ones(1,10) zeros(1,12) ones(1,18) zeros(1,15)];

%% Make sure all have same length
source1 = source1(1:numSlots);
source2 = source2(1:numSlots);
source3 = source3(1:numSlots);

%% ============================================================
% 1. WITHOUT TDM
% =============================================================
% Each source has a dedicated channel.
% When a source is idle, its dedicated channel is unused.

dedicated_total_slots = N * numSlots;

used_without_TDM = sum(source1) + ...
                    sum(source2) + ...
                    sum(source3);

eff_without_TDM = ...
    (used_without_TDM / dedicated_total_slots) * 100;


%% ============================================================
% 2. WITH STATISTICAL TDM
% =============================================================
% One common channel is shared.
% Whenever at least one source has data, the common channel
% can be used.

tdm_activity = source1 | source2 | source3;

used_with_TDM = sum(tdm_activity);

total_TDM_slots = numSlots;

eff_with_TDM = ...
    (used_with_TDM / total_TDM_slots) * 100;


%% ============================================================
% 3. IMPROVEMENT IN CHANNEL UTILIZATION
% =============================================================

improvement = eff_with_TDM - eff_without_TDM;

percentage_improvement = ...
    ((eff_with_TDM - eff_without_TDM) / eff_without_TDM) * 100;


%% ============================================================
% 4. DISPLAY RESULTS
% =============================================================

fprintf('\n=============================================\n');
fprintf('      CHANNEL UTILIZATION COMPARISON\n');
fprintf('=============================================\n');

fprintf('Number of sources              : %d\n',N);
fprintf('Time slots per source          : %d\n',numSlots);

fprintf('\nWITHOUT TDM\n');
fprintf('Total available channel slots  : %d\n',...
    dedicated_total_slots);

fprintf('Used channel slots             : %d\n',...
    used_without_TDM);

fprintf('Channel utilization            : %.2f %%\n',...
    eff_without_TDM);

fprintf('\nWITH STATISTICAL TDM\n');
fprintf('Total available channel slots  : %d\n',...
    total_TDM_slots);

fprintf('Used channel slots             : %d\n',...
    used_with_TDM);

fprintf('Channel utilization            : %.2f %%\n',...
    eff_with_TDM);

fprintf('\n---------------------------------------------\n');
fprintf('Improvement in utilization     : %.2f percentage points\n',...
    improvement);

fprintf('Relative improvement           : %.2f %%\n',...
    percentage_improvement);

fprintf('=============================================\n');


%% ============================================================
% 5. FIGURE 1 - SOURCE ACTIVITY
% =============================================================

figure('Color','w','Position',[100 100 1100 700]);

subplot(4,1,1)

stairs(1:numSlots,source1,...
    'LineWidth',3);

ylim([-0.2 1.2]);
xlim([1 numSlots]);
yticks([0 1]);
yticklabels({'Idle','Active'});
grid on;

title('Source 1 Activity',...
    'FontSize',15,'FontWeight','bold');

ylabel('Source 1');
set(gca,'FontSize',12);


subplot(4,1,2)

stairs(1:numSlots,source2,...
    'LineWidth',3);

ylim([-0.2 1.2]);
xlim([1 numSlots]);
yticks([0 1]);
yticklabels({'Idle','Active'});
grid on;

title('Source 2 Activity',...
    'FontSize',15,'FontWeight','bold');

ylabel('Source 2');
set(gca,'FontSize',12);


subplot(4,1,3)

stairs(1:numSlots,source3,...
    'LineWidth',3);

ylim([-0.2 1.2]);
xlim([1 numSlots]);
yticks([0 1]);
yticklabels({'Idle','Active'});
grid on;

title('Source 3 Activity',...
    'FontSize',15,'FontWeight','bold');

ylabel('Source 3');
set(gca,'FontSize',12);


subplot(4,1,4)

stairs(1:numSlots,tdm_activity,...
    'LineWidth',3);

ylim([-0.2 1.2]);
xlim([1 numSlots]);
yticks([0 1]);
yticklabels({'Idle','Used'});
grid on;

title('Shared TDM Channel Activity',...
    'FontSize',15,'FontWeight','bold');

xlabel('Time Slot');
ylabel('TDM');
set(gca,'FontSize',12);

sgtitle('Activity of Message Sources and Shared TDM Channel',...
    'FontSize',19,'FontWeight','bold');


%% ============================================================
% 6. FIGURE 2 - WITHOUT TDM
% =============================================================

figure('Color','w','Position',[100 100 1100 600]);

subplot(3,1,1)

stairs(1:numSlots,source1,...
    'LineWidth',3);

ylim([-0.2 1.2]);
yticks([0 1]);
yticklabels({'Unused','Used'});
grid on;
xlim([1 numSlots]);

title('Without TDM - Dedicated Channel 1',...
    'FontSize',15,'FontWeight','bold');

ylabel('Channel 1');
set(gca,'FontSize',12);


subplot(3,1,2)

stairs(1:numSlots,source2,...
    'LineWidth',3);

ylim([-0.2 1.2]);
yticks([0 1]);
yticklabels({'Unused','Used'});
grid on;
xlim([1 numSlots]);

title('Without TDM - Dedicated Channel 2',...
    'FontSize',15,'FontWeight','bold');

ylabel('Channel 2');
set(gca,'FontSize',12);


subplot(3,1,3)

stairs(1:numSlots,source3,...
    'LineWidth',3);

ylim([-0.2 1.2]);
yticks([0 1]);
yticklabels({'Unused','Used'});
grid on;
xlim([1 numSlots]);

title('Without TDM - Dedicated Channel 3',...
    'FontSize',15,'FontWeight','bold');

xlabel('Time Slot');
ylabel('Channel 3');
set(gca,'FontSize',12);

sgtitle(sprintf('WITHOUT TDM - Channel Utilization = %.2f %%',...
    eff_without_TDM),...
    'FontSize',19,'FontWeight','bold');


%% ============================================================
% 7. FIGURE 3 - WITH TDM
% =============================================================

figure('Color','w','Position',[100 100 1100 450]);

stairs(1:numSlots,tdm_activity,...
    'LineWidth',4);

ylim([-0.2 1.2]);
yticks([0 1]);
yticklabels({'Idle','Used'});
xlim([1 numSlots]);

grid on;

title(sprintf('WITH STATISTICAL TDM - Shared Channel Utilization = %.2f %%',...
    eff_with_TDM),...
    'FontSize',18,'FontWeight','bold');

xlabel('TDM Time Slot');
ylabel('Shared Channel');

set(gca,'FontSize',13);


%% ============================================================
% 8. FIGURE 4 - DIRECT COMPARISON
% =============================================================

figure('Color','w','Position',[200 150 900 600]);

efficiency_values = [eff_without_TDM eff_with_TDM];

bar(efficiency_values,'LineWidth',1.5);

grid on;

ylim([0 100]);

xticks([1 2]);
xticklabels({'Without TDM','With Statistical TDM'});

ylabel('Channel Utilization (%)');

title('Channel Utilization Comparison',...
    'FontSize',19,'FontWeight','bold');

set(gca,'FontSize',14);

% Display percentage values above bars
for k = 1:2
    
    text(k,...
        efficiency_values(k)+3,...
        sprintf('%.1f%%',efficiency_values(k)),...
        'HorizontalAlignment','center',...
        'FontSize',15,...
        'FontWeight','bold');
end


%% ============================================================
% 9. DISPLAY IMPROVEMENT
% =============================================================

figure('Color','w','Position',[250 200 850 500]);

bar([eff_without_TDM improvement],...
    'LineWidth',1.5);

grid on;

xticks([1 2]);
xticklabels({'Without TDM','Utilization Gain'});

ylabel('Percentage (%)');

title('Effect of TDM on Channel Utilization',...
    'FontSize',19,'FontWeight','bold');

set(gca,'FontSize',14);

text(1,eff_without_TDM+3,...
    sprintf('%.1f%%',eff_without_TDM),...
    'HorizontalAlignment','center',...
    'FontSize',15,...
    'FontWeight','bold');

text(2,improvement+3,...
    sprintf('+%.1f points',improvement),...
    'HorizontalAlignment','center',...
    'FontSize',15,...
    'FontWeight','bold');