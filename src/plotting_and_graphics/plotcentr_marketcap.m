function plotcentr_marketcap(A, marketcap, dates, dataset_type)
    A = 100*A;
    [m,n] = size(A);
    A = A(1:(m-1),1:n);

    if strcmp(dataset_type, 'azioni')
        t_sp  = dateshift(datetime(marketcap.date_iso,'InputFormat','yyyy-MM-dd'), 'start','day');
        t_req = dateshift(datetime(dates,'InputFormat','yyyy-MM-dd'), 'start','day');

        [tf, idx] = ismember(t_req, t_sp);
        v = NaN(numel(t_req),1);
        v(tf) = marketcap.close(idx(tf));

    elseif strcmp(dataset_type, 'crypto')
        % Uniforma le date (senza time zone)
        t_sp  = dateshift(datetime(marketcap.dates,'InputFormat','yyyy-MM-dd','TimeZone','local'), 'start','day'); t_sp.TimeZone = '';
        t_req = dateshift(datetime(dates,          'InputFormat','yyyy-MM-dd','TimeZone','local'), 'start','day'); t_req.TimeZone = '';

        [tf, idx] = ismember(t_req, t_sp);
        v = NaN(numel(t_req),1);
        v(tf) = marketcap.marketcapUSD(idx(tf));
    end

    C = v * ones(1,n);             % colori: invariati (per riga)

    % ----- CAP minimale: comprimi solo la geometria con arcsinh -----
    Zorig = abs(A);
    s = std(Zorig(:), 'omitnan');  % scala semplice (robusta abbastanza)
    if isnan(s) || s==0, s = 1; end
    Zplot = asinh(Zorig ./ s);     % geometria compressa

    [X, Y] = meshgrid(1:size(A,2), 1:size(A,1));
    surf(X, Y, Zplot, C);          % usa Zplot ma lascia i colori C
    shading interp
    colormap turbo
    colorbar

    % Rilabeling dei tick Z alla scala reale (pochi comandi, utile a leggere)
    ax = gca;
    zt = get(ax,'ZTick');
    set(ax,'ZTickLabel', arrayfun(@(t) sprintf('%.3g', s*sinh(t)), zt, 'UniformOutput', false));

    h = xlabel({'Indice della','criptovaluta'},'HorizontalAlignment','center');
    pos = get(h, 'Position'); set(h, 'Position', pos + [0 0.2 0]);

    h = ylabel({'Indice della','giornata'},'HorizontalAlignment','center');
    pos = get(h, 'Position'); set(h, 'Position', pos + [120 30 0]);

    zlabel('Importanza percentuale');
    view(45, 30)
end
