function [fig] = drawseq(seq, titleStr, Visible)
    if nargin < 3
        Visible = false;
    end

    if isempty(seq) || ~isvector(seq)
        error("输入必须是一个非空向量");
    end

    fig = figure('Visible', Visible);
    plot(seq, 'b');
    title(titleStr);
    xlabel('样本点');
    ylabel('幅度');
    grid on;
end