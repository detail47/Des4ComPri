% 参数定义
L = 2^10;               % M序列长度
SNR = 30;               % 信噪比
RB = 1e3;               % 码率
FS = 4e3;               % 采样率

ALPHA = 0.5;            % 根升余弦滤波器的alpha参数
% BWFN = RB/FS;           % 噪声带宽
BWFN = 1;               % 不根据滤波器带宽计算，而是直接添加噪声。！！！！
SPS = FS/RB;            % 每比特采样点数

% 操作流程的对象
SeqGens = Operates.SeqGen();    % 序列生成器
Coding = Code.all();            % 所有编码方式
Modulate = Modulation.all();    % 所有调制方式
Filters = Operates.Filter();    % 滤波器
Chans = Operates.Channel();     % 信道

% 操作流程的函数
% 序列生成函数
RandSeq = SeqGens.RandomSeq;            % 随机序列生成器
Mseq4 = SeqGens.M4Seq;                  % 4阶M序列生成器
Mseq = SeqGens.M15Seq;                  % 15阶M序列生成器
% 编码函数
Origin_Coding = Coding.OriginalCode;    % 原始编码
Conv_Coding = Coding.ConvCode213;       % 卷积编码
Hamming_Coding = Coding.Hamming74;      % 汉明编码
% 调制函数
QPSKB = Modulate.QPSKB;                 % QPSK调制(B方法)
QAM16 = Modulate.QAM16;                 % 16-QAM调制
% 滤波函数
RCOS_Filter = Filters.rcos(ALPHA, SPS); % 根升余弦滤波器
NO_Filter = Filters.no_filter;          % 无滤波器
% 信道函数
Chan = Chans.AWGN(SNR, BWFN);           % AWGN信道
Chan_R = Chans.RAYLEIGH(SNR, BWFN);     % 瑞利衰落信道
Chan_R2 = Chans.RAYLEIGH2(SNR, BWFN);   % 瑞利衰落信道2

% 选择的操作
Selected_SeqGen = Mseq;
Selected_Coding = Origin_Coding;
Selected_Modulate = QPSKB;
Selected_Filter = RCOS_Filter;
Selected_Channel = Chan;
Bits4Symbol = 2;

% 主要操作流程
seq = Selected_SeqGen(L);                                           % 生成M序列
encoded = Selected_Coding.encode(seq);                              % 编码
modulated = Selected_Modulate.modulate(encoded);                    % 星座映射
upsampled = upsample(modulated, SPS) * sqrt(SPS);                   % 上采样/归一化
filtered = Selected_Filter(upsampled);                              % 成型滤波/延时消除
received = Selected_Channel(filtered);                              % 信道噪声
matched = Selected_Filter(received);                                % 匹配滤波
downsampled = downsample(matched, SPS) / sqrt(SPS);                 % 下采样/归一化
demodulated = Selected_Modulate.demodulate(downsampled);            % 判决/星座解映射
decoded = Selected_Coding.decode(demodulated);                      % 解码
error_rate = Tools.ErrorCode(seq, decoded);                         % 计算误比特率
error_rate_symbol = Tools.ErrorSymbol(seq, decoded, Bits4Symbol);   % 计算误符号率

% 输出结果
disp(['误比特率: ', num2str(error_rate)]);
disp(['误码率: ', num2str(error_rate_symbol)]);

% 绘图
VIS = "off";
fig_seq_t = Tools.drawseq(seq(50:150), "M序列时域波形(切片)", VIS);
fig_encoded_t = Tools.drawseq(encoded(50:150), "编码后时域波形(切片)", VIS);
fig_modulated_c = Selected_Modulate.DrawConstellation(modulated, "发送端星座图", VIS);
[filtered_i, filtered_q] = Tools.Complex2IQ(filtered);
fig_filtered_i_e = Tools.draweye(filtered_i, SPS * 4, "成型滤波后I支路眼图", VIS);
fig_filtered_q_e = Tools.draweye(filtered_q, SPS * 4, "成型滤波后Q支路眼图", VIS);
fig_filtered_t = Tools.drawseq(filtered_i(50:150 * SPS), "成型滤波后I支路时域波形(切片)", VIS);
fig_filtered_q_t = Tools.drawseq(filtered_q(50:150 * SPS), "成型滤波后Q支路时域波形(切片)", VIS);
received_downsampled = downsample(received, SPS);
fig_received_c = Selected_Modulate.DrawConstellation(received_downsampled, "接收端星座图", VIS);
[matched_i, matched_q] = Tools.Complex2IQ(matched);
fig_matched_i_e = Tools.draweye(matched_i, SPS * 4, "匹配滤波后I支路眼图", VIS);
fig_matched_q_e = Tools.draweye(matched_q, SPS * 4, "匹配滤波后Q支路眼图", VIS);
fig_filter_t = Filters.draw(ALPHA, SPS, "滤波器响应", VIS);

% 保存图形
Tools.saveimg(fig_seq_t, "1.M序列时域波形");
Tools.saveimg(fig_encoded_t, "2.编码后时域波形");
Tools.saveimg(fig_modulated_c, "3.发送端星座图");
Tools.saveimg(fig_filtered_i_e, "4.1.成型滤波后I支路眼图");
Tools.saveimg(fig_filtered_q_e, "4.2.成型滤波后Q支路眼图");
Tools.saveimg(fig_filtered_t, "5.1.成型滤波后I支路时域波形");
Tools.saveimg(fig_filtered_q_t, "5.2.成型滤波后Q支路时域波形");
Tools.saveimg(fig_received_c, "6.接收端星座图");
Tools.saveimg(fig_matched_i_e, "7.1匹配滤波后I支路眼图");
Tools.saveimg(fig_matched_q_e, "7.2匹配滤波后Q支路眼图");
Tools.saveimg(fig_filter_t, "8.滤波器响应");

disp("运行完成，图形已保存。");
