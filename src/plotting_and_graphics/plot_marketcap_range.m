function plot_marketcap_range(S, tStart, tEnd)
%PLOT_MARKETCAP_RANGE  Plotta la capitalizzazione BTC tra due date.
%   plot_marketcap_range(S, tStart, tEnd)
%   - S: struct con campi S.dates e S.marketcapUSD
%   - tStart, tEnd: stringhe 'yyyy-MM-dd' o datetime

    % --- Controlli di base
    if ~isstruct(S) || ~isfield(S,'dates') || ~isfield(S,'marketcapUSD')
        error('La struct deve avere i campi "dates" e "marketcapUSD".');
    end
    mc = S.marketcapUSD(:);
    if numel(mc) ~= numel(S.dates)
        error('Lunghezze non coerenti: dates e marketcapUSD.');
    end

    % --- Conversione date in datetime robusta
    t = S.dates;
    if iscellstr(t) || isstring(t) || ischar(t)
        t = datetime(t,'InputFormat','yyyy-MM-dd');
    elseif isnumeric(t)
        t = datetime(t,'ConvertFrom','datenum');
    elseif ~isdatetime(t)
        error('Il campo "dates" deve essere string/cellstr/char/numeric o datetime.');
    end

    % Normalizza a inizio-giorno e rimuovi time zone (evita conflitti tz)
    t = dateshift(t(:), 'start','day');
    try t.TimeZone = ''; catch, end   %#ok<TRYNC>

    % --- Ordina per data
    [t, sortIdx] = sort(t);
    mc = mc(sortIdx);

    % --- Timetable e retime giornaliero con forward-fill
    TT = timetable(t, mc, 'VariableNames', {'MarketCapUSD'});  % row time si chiama 't'
    TTd = retime(TT, 'daily', 'previous');                     % usa valore precedente
    TTd.MarketCapUSD = fillmissing(TTd.MarketCapUSD, 'next');  % per l’eventuale buco iniziale

    % --- Intervallo richiesto (conversione input date)
    if ischar(tStart) || isstring(tStart), tStart = datetime(tStart,'InputFormat','yyyy-MM-dd'); end
    if ischar(tEnd)   || isstring(tEnd),   tEnd   = datetime(tEnd,  'InputFormat','yyyy-MM-dd'); end

    % Allinea a inizio-giorno e rimuovi time zone anche dagli input
    tStart = dateshift(tStart,'start','day');
    tEnd   = dateshift(tEnd,  'start','day');
    try
        tStart.TimeZone = '';
        tEnd.TimeZone   = '';
    catch
        % Se già vuote o non impostabili, ignora
    end

    if tEnd < tStart
        error('tEnd deve essere >= tStart.');
    end

    % --- Clip ai dati disponibili (row time = TTd.t)
    tMin = TTd.t(1);
    tMax = TTd.t(end);
    if tStart < tMin
        warning('tStart (%s) antecede i dati (%s). Si parte da %s.', string(tStart), string(tMin), string(tMin));
        tStart = tMin;
    end
    if tEnd > tMax
        warning('tEnd (%s) oltre i dati (%s). Si usa %s.', string(tEnd), string(tMax), string(tMax));
        tEnd = tMax;
    end

    mask = (TTd.t >= tStart) & (TTd.t <= tEnd);
    if ~any(mask)
        error('Nessun dato nell’intervallo richiesto.');
    end

    tplot = TTd.t(mask);
    yplot = TTd.MarketCapUSD(mask);

    % --- Scala Y “intelligente” (USD / miliardi / bilioni)
    maxv = max(yplot);
    if maxv >= 1e12
        factor = 1e12; unit = 'bilioni USD';
    elseif maxv >= 1e9
        factor = 1e9;  unit = 'miliardi USD';
    else
        factor = 1;    unit = 'USD';
    end

    % --- Plot
    figure; %#ok<FIGURE>
    plot(tplot, yplot./factor, 'LineWidth', 1.8);
    xtickformat('MMM');
    grid on;
    xlabel('Data');
    ylabel(['Capitalizzazione (' unit ')']);
    title(sprintf('Bitcoin Market Cap — dal %s al %s', datestr(tStart,'dd-mm-yyyy'), datestr(tEnd,'dd-mm-yyyy')));
end
