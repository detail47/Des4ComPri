function [error_rate] = ErrorCode(origin, received)
    if isempty(origin) || isempty(received)
        error("输入和接收数据不能为空");
    end
    if length(origin) ~= length(received)
        error("输入和接收数据长度不一致");
    end

    error_bits = sum(origin ~= received);
    error_rate = error_bits / length(origin);
end