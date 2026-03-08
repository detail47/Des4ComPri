classdef ConvCode < handle
    properties
        trellis;
        N;
        tblen;
    end

    methods
        function obj = ConvCode(N, P, tblen)
            obj.trellis = poly2trellis(N, P);
            obj.N = N;
            if nargin < 3
                obj.tblen = 5 * N;
            else
                obj.tblen = tblen;
            end
        end

        function [encoded] = encode(obj, input)
            if isempty(input) || ~isvector(input)
                error("输入必须是一个非空向量");
            end
            
            input = input(:);
            encoded = convenc(input, obj.trellis);
        end

        function [decoded] = decode(obj, input)
            if isempty(input) || ~isvector(input)
                error("输入必须是一个非空向量");
            end

            tblen_t = min(obj.tblen, length(input));
            input = input(:);
            decoded = vitdec(input, obj.trellis, tblen_t, 'trunc', 'hard');
        end
    end
end
