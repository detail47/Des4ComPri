% 误比特率与信噪比关系

% 理论误比特率
SNR_list = 0:2:30; % 信噪比范围
SNR_linear = 10.^(SNR_list/10);
BER_theory = 0.5 * erfc(sqrt(SNR_linear/2)); % 理论误码率公式
BER_Rayleigh = 1 - 1 ./ sqrt(1 + 1 ./ SNR_linear); % 瑞利衰落信道理论误码率公式

L = 2^18; % M序列长度
RB = 1e3; % 比特率
FS = 4e3; % 采样率
SPS = FS/RB; % 每比特采样点数
BWFN = RB/FS; % 噪声带宽

SeqGens = Operates.SeqGen(); % 所有序列生成器
Mseq = SeqGens.M15Seq; %  15阶M序列生成器

Coding = Code.all(); % 所有编码方式
Origin_Coding =  Coding.OriginalCode; % 原始编码
Conv_Coding = Coding.ConvCode213; % 卷积编码
Hamming_Coding = Coding.Hamming74; % 汉明编码

Modulate = Modulation.all(); % 所有调制方式
QPSK = Modulate.QPSKB;  % QPSK调制(B方法)
QAM16 = Modulate.QAM16; % 16-QAM调制

Filters = Operates.Filter(); % 所有滤波器
RCOS_Filter = Filters.rcos(0.5, SPS);
NO_Filter = Filters.no_filter; % 无滤波器

% 初始化
BER_origin = zeros(size(SNR_list)); % 原始编码误比特率
BER_origin_Rayleigh = zeros(size(SNR_list)); % 瑞利衰落信道原始编码误比特率
BER_conv = zeros(size(SNR_list)); % 卷积编码误比特率
BER_QAM16 = zeros(size(SNR_list)); % 16-QAM误比特率
BER_hamming = zeros(size(SNR_list)); % 汉明编码误比特率

SER_origin = zeros(size(SNR_list)); % 原始编码误码率
SER_origin_Rayleigh = zeros(size(SNR_list)); % 瑞利衰落信道原始编码误码率
SER_conv = zeros(size(SNR_list)); % 卷积编码误码率
SER_QAM16 = zeros(size(SNR_list)); % 16-QAM误码率
SER_hamming = zeros(size(SNR_list)); % 汉明编码误码率

for i = 1:length(SNR_list)
    SNR = SNR_list(i);
    Chan = Operates.Channel().AWGN(SNR, BWFN); % 信道函数
    Chan_R = Operates.Channel().RAYLEIGH(SNR, BWFN); % 瑞利衰落信道

    % 原始编码QPSK
    [BER_origin(i), SER_origin(i)] = Runner.Operate(L, RB, FS, Mseq, ...
        Origin_Coding, QPSK, Chan, RCOS_Filter, RCOS_Filter);
    % 卷积编码QPSK
    [BER_conv(i), SER_conv(i)] = Runner.Operate(L, RB, FS, Mseq, ...
        Conv_Coding, QPSK, Chan, RCOS_Filter, RCOS_Filter);
    % 原始编码16-QAM
    [BER_QAM16(i), SER_QAM16(i)] = Runner.Operate(L,  RB, FS, Mseq, ...
        Origin_Coding, QAM16, Chan, RCOS_Filter, RCOS_Filter);
    % 汉明编码QPSK
    [BER_hamming(i), SER_hamming(i)] = Runner.Operate(L,  RB, FS, Mseq, ...
        Hamming_Coding, QPSK, Chan, RCOS_Filter, RCOS_Filter);
    % 瑞利衰落信道原始编码QPSK
    [BER_origin_Rayleigh(i), SER_origin_Rayleigh(i)] = Runner.Operate(L, RB, FS, Mseq, ...
        Origin_Coding, QPSK, Chan_R, RCOS_Filter, RCOS_Filter);
end

% 绘制误比特率与信噪比关系图
VIS = "on";
fig = figure('Visible', VIS);
semilogy(SNR_list, BER_theory, 'k--', 'LineWidth', 2.5); hold on;
semilogy(SNR_list, BER_Rayleigh, 'Color', [0.3 0.3 0.9], 'LineStyle', '--', 'LineWidth', 2.5); hold on;
semilogy(SNR_list, BER_origin, 'Color', [0.85 0.33 0.1], 'LineWidth', 1.8); hold on;
semilogy(SNR_list, BER_conv, 'Color', [0.47 0.67 0.19], 'LineWidth', 1.8); hold on;
semilogy(SNR_list, BER_hamming, 'Color', [0.49 0.18 0.56], 'LineWidth', 1.8); hold on;
semilogy(SNR_list, BER_QAM16, 'Color', [0.93 0.69 0.13], 'LineWidth', 1.8); hold on;
semilogy(SNR_list, BER_origin_Rayleigh, 'Color', [0.3 0.75 0.93], 'LineWidth', 1.8); hold on;
grid on;
xlabel('信噪比 (dB)');
ylabel('误比特率');
title('误比特率与信噪比关系');
legend( '原始-高斯-QPSK<理论>', ...
    '原始-瑞利-QPSK<理论>', ...
    '原始-高斯-QPSK', ...
    '卷积-高斯-QPSK' , ...
    '汉明-高斯-QPSK', ...
    '原始-高斯-16QAM', ...
    '原始-瑞利-QPSK', ...
    'Location', 'northeast', ...
    'FontSize', 6);
grid on;
set(gca, 'YScale', 'log');
set(gca, 'XLim', [0 30]);
set(gca, 'YLim', [1e-7 1]);

fig2 = figure('Visible', VIS);
semilogy(SNR_list, SER_origin, 'Color', [0.85 0.33 0.1], 'LineWidth', 1.8); hold on;
semilogy(SNR_list, SER_conv, 'Color', [0.47 0.67 0.19], 'LineWidth', 1.8); hold on;
semilogy(SNR_list, SER_hamming, 'Color', [0.49 0.18 0.56], 'LineWidth', 1.8); hold on;
semilogy(SNR_list, SER_QAM16, 'Color', [0.93 0.69 0.13], 'LineWidth', 1.8); hold on;
semilogy(SNR_list, SER_origin_Rayleigh, 'Color', [0.3 0.75 0.93], 'LineWidth', 1.8); hold on;
grid on;
xlabel('信噪比 (dB)');
ylabel('误码率');
title('误码率与信噪比关系');
legend( ...
    '原始-高斯-QPSK', ...
    '卷积-高斯-QPSK', ...
    '汉明-高斯-QPSK', ...
    '原始-高斯-16QAM', ...
    '原始-瑞利-QPSK', ...
    'Location', 'northeast', ...
    'FontSize', 6);
set(gca, 'YScale', 'log');
set(gca, 'XLim', [0 30]);
set(gca, 'YLim', [1e-6 1]);

fig3 = figure('Visible', VIS);
semilogy(SNR_list, BER_theory, 'k--', 'LineWidth', 2.5); hold on;
semilogy(SNR_list, BER_Rayleigh, 'Color', [0.3 0.3 0.9], 'LineStyle', '--', 'LineWidth', 2.5); hold on;
semilogy(SNR_list, BER_origin, 'Color', [0.85 0.33 0.1], 'LineWidth', 1.8); hold on;
semilogy(SNR_list, BER_conv, 'Color', [0.47 0.67 0.19], 'LineWidth', 1.8); hold on;
semilogy(SNR_list, BER_hamming, 'Color', [0.49 0.18 0.56], 'LineWidth', 1.8); hold on;
semilogy(SNR_list, BER_QAM16, 'Color', [0.93 0.69 0.13], 'LineWidth', 1.8); hold on;
semilogy(SNR_list, BER_origin_Rayleigh, 'Color', [0.3 0.75 0.93], 'LineWidth', 1.8); hold on;
semilogy(SNR_list, SER_origin, 'Color', [0.85 0.33 0.1], 'LineWidth', 1.8, 'LineStyle', '--'); hold on;
semilogy(SNR_list, SER_conv, 'Color', [0.47 0.67 0.19], 'LineWidth', 1.8, 'LineStyle', '--'); hold on;
semilogy(SNR_list, SER_hamming, 'Color', [0.49 0.18 0.56], 'LineWidth', 1.8, 'LineStyle', '--'); hold on;
semilogy(SNR_list, SER_QAM16, 'Color', [0.93 0.69 0.13], 'LineWidth', 1.8, 'LineStyle', '--'); hold on;
semilogy(SNR_list, SER_origin_Rayleigh, 'Color', [0.3 0.75 0.93], 'LineWidth', 1.8, 'LineStyle', '--'); hold on;
grid on;
xlabel('信噪比 (dB)');
ylabel('误比特率/误码率');
legend( ...
    '原始-高斯-QPSK<理论误比特率>', ...
    '原始-瑞利-QPSK<理论误比特率>', ...
    '原始-高斯-QPSK<误比特率>', ...
    '卷积-高斯-QPSK<误比特率>' , ...
    '汉明-高斯-QPSK<误比特率>', ...
    '原始-高斯-16QAM<误比特率>', ...
    '原始-瑞利-QPSK<误比特率>', ...
    '原始-高斯-QPSK<误码率>', ...
    '卷积-高斯-QPSK<误码率>' , ...
    '汉明-高斯-QPSK<误码率>', ...
    '原始-高斯-16QAM<误码率>', ...
    '原始-瑞利-QPSK<误码率>', ...
    'Location', 'northeast', ...
    'FontSize', 6);
set(gca, 'YScale', 'log');
set(gca, 'XLim', [0 30]);
set(gca, 'YLim', [1e-6 1]);

% 保存图像
Tools.saveimg(fig, "0.1.误比特率比较")
Tools.saveimg(fig2, "0.2.误码率比较")
Tools.saveimg(fig3, "0.3.误比特率与误码率比较")
disp("运行完成，图像已保存。");
