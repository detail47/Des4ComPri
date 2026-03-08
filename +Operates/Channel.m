function Funcs = Channel()
    Funcs.AWGN = @(SNR, Bandwidth) @(Signal)  awgn_c(Signal, SNR, Bandwidth);
    Funcs.RAYLEIGH = @(SNR, Bandwidth) @(Signal) rayleigh_c(Signal, SNR, Bandwidth);
    Funcs.RAYLEIGH2 = @(SNR, Bandwidth) @(Signal) rayleigh_c2(Signal, SNR, Bandwidth);
    Funcs.Combine = @(channels) @(Signal) combine_channels(Signal, channels);
end

function [out] = awgn_c(Signal, SNR, BWFN)
    SNR = SNR + 10 * log10(BWFN);
    Signal = Signal(:);
    out = awgn(Signal, SNR);
end

function [out] = rayleigh_c(Signal, SNR, BWFN)
    Signal = Signal(:);
    h = sqrt(1/2) * (randn(size(Signal)) + 1i * randn(size(Signal)));
    out = Signal .* h;
    out = awgn(out, SNR + 10 * log10(BWFN));
    out = out ./ h;         % 均衡
    out = out(:);
end

function [out] = rayleigh_c2(Signal, SNR, BWFN)
    Signal = Signal(:);
    h = sqrt(1/2) * (randn(size(Signal)) + 1i * randn(size(Signal)));
    out = Signal .* h;
    out = awgn(out, SNR + 10 * log10(BWFN));
    out = out(:);
end

function [out] = combine_channels(Signal, channels)
    Signal = Signal(:);
    out = Signal;
    for i = 1:length(channels)
        out = channels{i}(out);
    end
end
