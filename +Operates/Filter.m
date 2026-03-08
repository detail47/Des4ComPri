function Funcs = Filter()
    Funcs.rcos = @(rolloff, sps) @(signal) rcosfilter(rolloff, sps, signal);
    Funcs.no_filter = @(signal) signal;
    Funcs.draw = @(rolloff, sps, titleStr, Visible) drawfilter(rolloff, sps, titleStr, Visible);
end

function y = rcosfilter(rolloff, sps, x)
    b = rcosdesign(rolloff, 10, sps, 'sqrt');
    y = conv(x, b);
    y = EliminateDelay(b, y);
end

function y = EliminateDelay(b, x)
    delay = (length(b) - 1) / 2;
    drop_end = length(b) - delay - 1;
    y = x(delay + 1:end - drop_end);
end

function fig = drawfilter(rolloff, sps, titleStr, Visible)
    fig = figure('Visible', Visible);
    b = rcosdesign(rolloff, 10, sps, 'sqrt');
    plot(b, 'LineWidth', 1.5);
    grid on;
    title(titleStr);
    xlabel('采样点');
    ylabel('幅值');
end
