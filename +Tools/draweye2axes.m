function draweye2axes(seq, Sps, titleStr, AxesHandle)
    if isempty(seq) || ~isvector(seq)
        error("输入必须是一个非空向量");
    end
    if Sps <= 0
        error("采样点数Sps必须大于0");
    end

    N = floor(length(seq) / Sps);
    N = min(N, 300);
    t = (0:Sps-1) / Sps;
    hold(AxesHandle, 'on');
    for k = 1:N
        idx = (k-1)*Sps + (1:Sps);
        h = plot(AxesHandle, t, seq(idx), 'b', 'LineWidth', 2);
        h.Color(4) = 0.2;
    end
    hold(AxesHandle, 'off');
    title(AxesHandle, titleStr);
    ylabel(AxesHandle, '幅度');
    ylim(AxesHandle, [-2.5, 2.5]);
    grid(AxesHandle, 'on');
end