function fig = draweye(seq, Sps, titleStr, Visible)
    if isempty(seq) || ~isvector(seq)
        error("输入必须是一个非空向量");
    end
    if Sps <= 0
        error("采样点数Sps必须大于0");
    end

    N = floor(length(seq) / Sps);
    N = min(N, 300);
    t = (0:Sps-1) / Sps;
    fig = figure('Visible', Visible);
    hold on;
    for k = 1:N
        idx = (k-1)*Sps + (1:Sps);
        h = plot(t, seq(idx), 'b', 'LineWidth', 2);
        h.Color(4) = 0.2;
    end
    hold off;
    ylabel('幅度');
    ylim([-2.5, 2.5]);
    title(titleStr);
    grid on;
end
