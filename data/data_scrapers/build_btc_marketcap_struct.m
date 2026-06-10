function btc = build_btc_marketcap_struct(startDate, endDate)
%BUILD_BTC_MARKETCAP_STRUCT Market cap BTC (USD) giornaliera in una struct (no API key).
% Sorgente: Blockchain.com Charts API -> chart "market-cap".
% btc = build_btc_marketcap_struct() usa 2024-09-01 : 2025-04-30.
% btc = build_btc_marketcap_struct(startDate, endDate) accetta "yyyy-mm-dd" o datetime.

    %---------------------- Parametri di default ---------------------------%
    if nargin < 1 || isempty(startDate), startDate = '2024-09-01'; end
    if nargin < 2 || isempty(endDate),   endDate   = '2025-04-30'; end

    % Normalizza input -> datetime UTC (solo data)
    if ~isa(startDate,'datetime')
        startDate = datetime(startDate,'InputFormat','yyyy-MM-dd','TimeZone','UTC');
    else
        if isempty(startDate.TimeZone), startDate.TimeZone = 'UTC'; end
    end
    if ~isa(endDate,'datetime')
        endDate = datetime(endDate,'InputFormat','yyyy-MM-dd','TimeZone','UTC');
    else
        if isempty(endDate.TimeZone), endDate.TimeZone = 'UTC'; end
    end
    startDate = dateshift(startDate,'start','day');
    endDate   = dateshift(endDate,  'start','day');
    if endDate < startDate, error('endDate deve essere >= startDate.'); end

    %---------------------- Chiamata API Blockchain.com --------------------%
    baseUrl = 'https://api.blockchain.info/charts/market-cap';
    url = sprintf('%s?start=%s&format=json&sampled=false', ...
                  baseUrl, datestr(startDate,'yyyy-mm-dd'));
    opts = weboptions('Timeout', 60);

    data = [];
    for attempt = 1:3
        try
            data = webread(url, opts);
            break
        catch err
            if attempt == 3, rethrow(err); else, pause(1.5*attempt); end
        end
    end

    %---------------------- Parsing ----------------------------------------%
    if ~isstruct(data) || ~isfield(data,'values')
        error('Risposta API inattesa: campo "values" assente.');
    end
    vals = data.values;
    if isempty(vals)
        error('Nessun dato ricevuto dalla Charts API.');
    end

    x = arrayfun(@(s) s.x, vals);    % epoch seconds
    y = arrayfun(@(s) s.y, vals);    % market cap USD
    t = datetime(x, 'ConvertFrom','posixtime', 'TimeZone','UTC');

    % Ordina (per robustezza) e costruisci timetable
    [t, ord] = sort(t);
    y = y(ord);
    TT = timetable(t(:), y(:), 'VariableNames', {'MarketCapUSD'});

    % Taglia al range richiesto
    TT = TT(timerange(startDate, endDate + days(1) - seconds(1)), :);

    % Serie giornaliera completa: passa direttamente il vettore di date
    desiredDays = (startDate:endDate).';
    TTdaily = retime(TT, desiredDays, 'last');

    % Riempimento buchi: primo valore mancante -> primo noto, poi forward-fill
    if isnan(TTdaily.MarketCapUSD(1))
        fk = find(~isnan(TTdaily.MarketCapUSD), 1, 'first');
        if ~isempty(fk), TTdaily.MarketCapUSD(1:fk-1) = TTdaily.MarketCapUSD(fk); end
    end
    TTdaily.MarketCapUSD = fillmissing(TTdaily.MarketCapUSD,'previous');
    if any(isnan(TTdaily.MarketCapUSD))
        TTdaily.MarketCapUSD = fillmissing(TTdaily.MarketCapUSD,'next');
    end

    %---------------------- Struct finale ----------------------------------%
    btc = struct();
    btc.symbol        = 'BTC';
    btc.currency      = 'USD';
    btc.source        = 'Blockchain.com Charts API: /charts/market-cap';
    btc.startDate     = startDate;
    btc.endDate       = endDate;
    btc.dates         = TTdaily.Properties.RowTimes;
    btc.marketcapUSD  = TTdaily.MarketCapUSD;
    btc.timetable     = TTdaily;
    btc.last_updated  = datetime('now','TimeZone','UTC');
end
