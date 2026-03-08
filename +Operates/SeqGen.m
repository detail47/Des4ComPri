function Funcs = SeqGen()
    Funcs.RandomSeq = @RandomSeq;
    Funcs.MSeq = @(N) @(L) MSeqGen(N, L);
    Funcs.MSeqGen = @MSeqGen;
    Funcs.M4Seq = @(L) MSeqGen(4, L);
    Funcs.M15Seq = @(L) MSeqGen(15, L);
end

function [seq]  = MSeqGen(N, L)
    if N < 1 || L < 1
        error("M序列初始化参数错误");
    end

    % 本原多项式和初始条件
    poly = getPoly(N);
    init = [zeros(1, N-1), 1];

    pn = comm.PNSequence(           ...
        Polynomial=poly,            ...
        InitialConditions=init,     ...
        SamplesPerFrame=L           ...
        );

    % 生成M序列
    seq = pn();
end

function [poly] = getPoly(N)
    poly_dict = {
        2, [2, 1, 0];
        3, [3, 1, 0];
        4, [4, 1, 0];
        5, [5, 2, 0];
        6, [6, 1, 0];
        7, [7, 3, 0];
        8, [8, 4, 3, 2, 0];
        9, [9, 4, 0];
        10, [10, 3, 0];
        11, [11, 2, 0];
        12, [12, 6, 4, 1, 0];
        13, [13, 4, 3, 1, 0];
        14, [14, 10, 6, 1, 0];
        15, [15, 1, 0];

    };
    % 查找对应的多项式
    idx = find([poly_dict{:, 1}] == N, 1);
    if isempty(idx)
        error("多项式未在字典中找到");
    end
    poly = poly_dict{idx, 2};
end

function [seq] = RandomSeq(L)
    if L < 1
        error("随机序列长度必须大于0");
    end

    % 生成随机序列
    seq = randi([0, 1], L, 1);
end
    

