classdef Hamming < handle
    properties
        N;
        K;
    end

    methods
        function obj = Hamming(N, K)
            if nargin < 2
                N = 7; % 默认值
                K = 4; % 默认值
            end
            obj.N = N; % 总位数
            obj.K = K; % 信息位数
        end
        function [encoded] = encode(obj, input)
            if isempty(input) || ~isvector(input) || mod(length(input), obj.K) ~= 0
                error("输入必须是一个非空向量, 且长度必须是K的整数倍");
            end
            input = input(:); % 确保输入是列向量
            encoded = encode(input, obj.N, obj.K, 'hamming/binary');
        end
        function [decoded] = decode(obj, input)
            if isempty(input) || ~isvector(input) ||  mod(length(input), obj.N) ~= 0
                error("输入必须是一个非空向量, 且长度必须是N的整数倍");
            end
            input = input(:); % 确保输入是列向量
            decoded = decode(input, obj.N, obj.K, 'hamming/binary');
        end
    end
end