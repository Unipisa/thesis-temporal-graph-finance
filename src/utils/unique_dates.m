function outDates = unique_dates(inDates)
    if ~iscell(inDates)
        error('Input deve essere un cell array di date (stringhe).');
    end

    % usa unique per eliminare ripetizioni
    %outDates = unique(inDates);

    % se vuoi mantenere l'ordine originale di apparizione:
    [~, idx] = unique(inDates, 'stable');
    outDates = inDates(sort(idx));
end
