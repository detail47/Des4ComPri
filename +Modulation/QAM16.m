classdef QAM16 < handle
    properties
        % 16QAM格雷码排列
        Points = [  ...
            -1.5+1.5j, -1.5+0.5j, -1.5-1.5j, -1.5-0.5j, ...
            -0.5+1.5j, -0.5+0.5j, -0.5-1.5j, -0.5-0.5j, ...
             1.5+1.5j,  1.5+0.5j,  1.5-1.5j,  1.5-0.5j, ...
             0.5+1.5j,  0.5+0.5j,  0.5-1.5j,  0.5-0.5j ...
        ].'/sqrt(2.5);
    end
    methods
        function obj = QAM16(Points)
            if nargin > 0 && ~isempty(Points) && isvector(Points) && length(Points) == 16
                obj.Points = Points(:);
            end
        end
        
        % 星座映射
        function [modulated] = modulate(obj, bits)
            if isempty(bits) || ~isvector(bits) || any(bits ~= 0 & bits ~= 1)
                error("输入必须是一个非空二进制向量");
            end
            if mod(length(bits), 4) ~= 0
                error("输入的二进制向量长度必须是4的倍数");
            end

            symbols = reshape(bits, 4, []);
            indices = bi2de(symbols.', 'left-msb') + 1;
            modulated = obj.Points(indices(:));
        end
        
        % 判决+星座解映射
        function [demodulated] = demodulate(obj, symbols)
            if isempty(symbols) || ~isvector(symbols)
                error("输入必须是一个非空向量");
            end

            distances = abs(symbols(:) - obj.Points.');
            [~, indices] = min(distances, [], 2);
            demodulated = de2bi(indices - 1, 4, 'left-msb');
            demodulated = reshape(demodulated.', [], 1);
        end
        
        % 归一化
        function y = Normalize(~, symbols)
            if isempty(symbols) || ~isvector(symbols)
                error("输入必须是一个非空向量");
            end

            avrgPower = mean(abs(symbols).^2);
            y = symbols / sqrt(avrgPower);
        end
        
        function fig = DrawConstellation(obj, symbols, titleStr, Visible)
            if nargin < 4
                Visible = false;
            end

            if isempty(symbols) || ~isvector(symbols)
                error("输入必须是一个非空向量");
            end

            fig = figure('Visible', Visible);
            scatter(real(symbols), imag(symbols), 'b', 'filled');
            hold on;
            plot(real(obj.Points), imag(obj.Points), 'rx', 'MarkerSize', 10, 'LineWidth', 2);
            title(titleStr);
            legend('接收符号', '理想符号');
            xlabel('实部');
            ylabel('虚部');
            xlim([-1.5, 1.5]);
            axis equal;
            grid on;
            hold off;
        end
        function DrawConstellation2Axes(obj, symbols, titleStr, AxesHandle)
            if isempty(symbols) || ~isvector(symbols)
                error("输入必须是一个非空向量");
            end

            scatter(AxesHandle, real(symbols), imag(symbols), 'b', 'filled');
            hold(AxesHandle, 'on');
            plot(AxesHandle, real(obj.Points), imag(obj.Points), 'rx', 'MarkerSize', 10, 'LineWidth', 2);
            title(AxesHandle, titleStr);
            legend(AxesHandle, '接收符号', '理想符号');
            xlabel(AxesHandle, '实部');
            ylabel(AxesHandle, '虚部');
            ylim(AxesHandle, [-2.5, 2.5]);
            axis(AxesHandle, 'equal');
            grid(AxesHandle, 'on');
            hold(AxesHandle, 'off');
        end
    end
end
