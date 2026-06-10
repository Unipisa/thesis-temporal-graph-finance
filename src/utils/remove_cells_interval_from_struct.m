function S = remove_cells_interval_from_struct(S, idxStart, idxEnd)
% Rimuove gli indici [idxStart:idxEnd] da TUTTI i campi vettoriali utili:
% - cell array (Date, ecc.)
% - vettori numerici (es. Close)
% - vettori string/datetime
%
% Campi non vettoriali vengono ignorati.

    if idxEnd < idxStart
        error('idxEnd (%d) deve essere >= idxStart (%d).', idxEnd, idxStart);
    end

    tickers = fieldnames(S);
    for t = 1:numel(tickers)
        tk   = tickers{t};
        subS = S.(tk);
        if ~isstruct(subS), continue; end

        flds = fieldnames(subS);
        for f = 1:numel(flds)
            fn = flds{f};
            v  = subS.(fn);

            % Considera solo vettori (riga o colonna)
            if ~isvector(v), continue; end
            n = numel(v);
            if n == 0, continue; end

            % Clamping dell'intervallo ai limiti validi
            a = max(1, idxStart);
            b = min(n, idxEnd);
            if a > b, continue; end

            % Rimozione in base al tipo
            if iscell(v)
                v(a:b) = [];
                subS.(fn) = v;

            elseif isnumeric(v)
                v(a:b) = [];
                subS.(fn) = v;

            elseif isstring(v)
                v(a:b) = [];
                subS.(fn) = v;

            elseif isdatetime(v)
                v(a:b) = [];
                subS.(fn) = v;

            else
                % altri tipi vettoriali ignorati (es. categorical, ecc.)
                % aggiungi altri elseif se ti servono
            end
        end

        S.(tk) = subS;
    end
end
