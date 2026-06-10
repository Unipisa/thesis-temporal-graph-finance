function plot_stock_prices(structData)
% PLOT_STOCK_PRICES - Plotta più ticker in due grafici:
% (1) normalizzazione rispetto al primo valore;
% (2) Z-score.
% Ogni ticker deve contenere i campi .Date, .Time, .Close

    tickers = fieldnames(structData);
    numTickers = length(tickers);
    cmap = jet(numTickers);  % Colormap distinta

    %% --- Primo grafico: Normalizzazione rispetto al primo valore ---
    f1 = figure('Name', 'Normalizzazione rispetto al primo valore', 'Color','w');
    hold on;

    for i = numTickers:-1:1
        data = structData.(tickers{i});
        [timestamps, closePrices] = extract_time_series(data);

        % Salta se dati insufficienti o incoerenti
        if isempty(timestamps) || numel(timestamps) ~= numel(closePrices)
            warning('Dati non validi per %s. Saltato.', tickers{i});
            continue;
        end
        if closePrices(1) == 0
            warning('Primo prezzo zero per %s. Saltato.', tickers{i});
            continue;
        end

        % Normalizzazione
        normPrices = closePrices / closePrices(1);
        h = plot(timestamps, normPrices, ...
                 'Color', cmap(i,:), 'LineWidth', 1);

        % Data tip: aggiungi riga "Ticker"
        try
            r = dataTipTextRow('Ticker', repmat(string(tickers{i}), numel(normPrices), 1));
            h.DataTipTemplate.DataTipRows(end+1) = r;
        catch
        end
    end

    hold off;
    grid on;
    title('Prezzi normalizzati rispetto al primo valore');
    xlabel('Data e ora'); ylabel('Prezzo relativo');
    datacursormode(f1, 'on');

    %% --- Secondo grafico: Z-score ---
    f2 = figure('Name', 'Normalizzazione Z-score', 'Color','w');
    hold on;

    for i = numTickers:-1:1
        data = structData.(tickers{i});
        [timestamps, closePrices] = extract_time_series(data);

        if isempty(timestamps) || numel(timestamps) ~= numel(closePrices)
            continue;
        end

        mu = mean(closePrices);
        sigma = std(closePrices);
        if sigma == 0 || isnan(sigma)
            continue;
        end

        z = (closePrices - mu) / sigma;
        h = plot(timestamps, z, ...
                 'Color', cmap(i,:), 'LineWidth', 1);

        try
            r = dataTipTextRow('Ticker', repmat(string(tickers{i}), numel(z), 1));
            h.DataTipTemplate.DataTipRows(end+1) = r;
        catch
        end
    end

    hold off;
    grid on;
    title('Prezzi normalizzati tramite Z-score');
    xlabel('Data e ora'); ylabel('Z-score');
    datacursormode(f2, 'on');
end

function [timestamps, closePrices] = extract_time_series(tickerData)
% EXTRACT_TIME_SERIES - Combina Date e Time in datetime, restituisce anche i Close
    try
        n = numel(tickerData.Date);
        if numel(tickerData.Time) ~= n || numel(tickerData.Close) ~= n
            timestamps = [];
            closePrices = [];
            return;
        end

        % conversione vettorializzata
        D = string(tickerData.Date);
        T = string(tickerData.Time);
        timestamps = datetime(D + " " + T, 'InputFormat', 'yyyy-MM-dd HH:mm');

        % ordina
        [timestamps, idx] = sort(timestamps);
        closePrices = tickerData.Close(idx);
    catch
        timestamps = [];
        closePrices = [];
    end
end
