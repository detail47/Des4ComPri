function [BER, SER] = Operate(L, RB, FS, Mseq, Coding, Modulate, Chan, ShapingFilter, MatchedFilter)
    RESAMPLE_RATE = FS / RB; % 重采样率

    % 主要过程
    seq = Mseq(L);                                                  % 生成M序列
    encoded_seq = Coding.encode(seq);                               % 编码

    Constel_seq = Modulate.modulate(encoded_seq);                   % 星座映射
    Con_seq_fs = upsample(Constel_seq, RESAMPLE_RATE);              % 重采样
    % Con_seq_fs = Modulate.Normalize(Con_seq_fs);                    % 归一化
    Con_seq_fs = Con_seq_fs * sqrt(RESAMPLE_RATE);                  % 归一化

    filtered = ShapingFilter(Con_seq_fs);                     % 成型滤波/延时消除

    noise = Chan(filtered);                                       % 信道噪声

    Constel_rec_fs = MatchedFilter(noise);                        % 匹配滤波
    Constel_rec = downsample(Constel_rec_fs, RESAMPLE_RATE);        % 重采样回原码率
    % Constel_rec = Modulate.Normalize(Constel_rec);                  % 归一化
    Constel_rec = Constel_rec / sqrt(RESAMPLE_RATE);                % 归一化
    received_seq = Modulate.demodulate(Constel_rec);                % 判决/星座解映射

    decoded_seq = Coding.decode(received_seq);                      % 解码
    BER = Tools.ErrorCode(seq, decoded_seq);                     % 计算误比特率
    SER = Tools.ErrorSymbol(seq, decoded_seq, 2);                % 计算误符号率
end