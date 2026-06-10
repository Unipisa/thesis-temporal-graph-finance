function plotcentr_marketcap_log(A, marketcap, dates, dataset_type)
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
        t_sp  = dateshift(datetime(marketcap.dates,'InputFormat','yyyy-MM-dd','TimeZone','local'), 'start','day'); 
        t_sp.TimeZone = '';
        t_req = dateshift(datetime(dates,          'InputFormat','yyyy-MM-dd','TimeZone','local'), 'start','day'); 
        t_req.TimeZone = '';

        [tf, idx] = ismember(t_req, t_sp);
        v = NaN(numel(t_req),1);
        v(tf) = marketcap.marketcapUSD(idx(tf));
    end

    C = v * ones(1,n);             % colori: invariati (per riga)

    % ----- CAP logaritmico: comprimi solo la geometria con log1p -----
    Zorig = abs(A);
    s = 0.3*std(Zorig(:), 'omitnan');  % scala
    if isnan(s) || s==0, s = 1; end
    Zplot = log1p(Zorig ./ s);     % geometria compressa logaritmica

    [X, Y] = meshgrid(1:size(A,2), 1:size(A,1));
    surf(X, Y, Zplot, C);          % usa Zplot ma lascia i colori C
    shading interp
    colormap turbo
    colorbar

    % Rilabeling dei tick Z alla scala reale (arrotondati a max 1 decimale)
    ax = gca;
    zt = get(ax,'ZTick');
    z_real = s*(exp(zt)-1);
    z_real_round = round(z_real,1);   % arrotonda a 1 decimale
    set(ax,'ZTickLabel', arrayfun(@(t) num2str(t), z_real_round, 'UniformOutput', false));

    h = xlabel({'Indice della','criptovaluta'},'HorizontalAlignment','center');
    pos = get(h, 'Position'); set(h, 'Position', pos + [0 0.2 0]);

    h = ylabel({'Indice della','giornata'},'HorizontalAlignment','center');
    pos = get(h, 'Position'); set(h, 'Position', pos + [120 30 0]);

    zlabel('Importanza percentuale');
    view(45, 30)
end
