function T = maxplotcentr(A, stocks, k)
    %the codes builds a table examining the peak values of the input matrix A 
    %(which contains the results of a centrality measure)
    A = 100*A; %importanza percentuale
    [m,n] = size(A);
    v = A(m,:);
    A = A(1:(m-1),1:n);

    [sortedVals, sortedIdx] = sort(A(:), 'descend');
    topIdx = sortedIdx(1:k);
    vals = sortedVals(1:k);
    [rows, Cap] = ind2sub(size(A), topIdx);
    fn = fieldnames(stocks);   % elenco dei campi (sottostruct)
    dates = stocks.(fn{1}).Date;
    [~, idx] = unique(dates, 'stable');
    unique_dates = dates(sort(idx));
    
    %definizione di giorni e Tickers output
    Tickers = strings(k,1); Data = strings(k,1);
    for i = 1:k
        Tickers(i) = fn{Cap(i)};
        Data(i) = unique_dates{rows(i)};
    end
    Data  = datetime(Data,'InputFormat','yyyy-MM-dd');  % parsing

    [sortedVals, sortedIdx] = sort(v, 'descend');
    topIdx = sortedIdx(1:k)';
    valsm = sortedVals(1:k)';
    
    %definizione di Tickers output
    Tickersm = strings(k,1);
    for i = 1:10
        Tickersm(i) = fn{topIdx(i)};
    end
    Azienda = ticker2name(Tickers);
    Aziendam = ticker2name(Tickersm);
    
    T = table(Cap, Azienda, Data, vals, topIdx, Aziendam, valsm);
    %T = table(Cap, Tickers, Azienda, Data, vals, topIdx, Tickersm, Aziendam, valsm);
end
