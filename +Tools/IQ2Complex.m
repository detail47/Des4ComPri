function C = IQ2Complex(I, Q)
    if length(I) ~= length(Q)
        error('I、Q分量长度不一致');
    end

    C = I + 1i * Q;
    C = C(:);
end