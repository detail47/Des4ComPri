function [error_rate] = ErrorSymbol(origin, received, num_bits)
    if isempty(origin) || isempty(received)
        error("输入和接收数据不能为空");
    end
    if length(origin) ~= length(received)
        error("输入和接收数据长度不一致");
    end

    origin_symbols = reshape(origin, num_bits, []);
    received_symbols = reshape(received, num_bits, []);
    origin_data = bi2de(origin_symbols', 'left-msb');
    received_data = bi2de(received_symbols', 'left-msb');
    error_symbols = sum(origin_data ~= received_data);
    error_rate = error_symbols / length(origin_data);
end